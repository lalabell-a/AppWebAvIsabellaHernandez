$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Net.Http
$root=Split-Path $PSScriptRoot
$out=Join-Path $root 'Evidencias\REST'
$null=New-Item $out -ItemType Directory -Force
$handler=New-Object Net.Http.HttpClientHandler
$handler.UseProxy=$false
$client=New-Object Net.Http.HttpClient($handler)
$client.DefaultRequestHeaders.Accept.ParseAdd('application/xml')
$client.Timeout=[TimeSpan]::FromSeconds(20)
$base='http://localhost:8097/api/song'
$results=New-Object 'System.Collections.Generic.List[string]'
function Check($condition,$message) { if(!$condition){throw "FALLO: $message"}; $results.Add("OK: $message") }
function Request($verb,$url,$body=$null,$type='application/xml') {
    $request=New-Object Net.Http.HttpRequestMessage([Net.Http.HttpMethod]::new($verb),$url)
    if($null -ne $body){$request.Content=New-Object Net.Http.StringContent($body,[Text.Encoding]::UTF8,$type)}
    $r=$client.SendAsync($request).GetAwaiter().GetResult()
    $s=$r.Content.ReadAsStringAsync().GetAwaiter().GetResult()
    $result=[pscustomobject]@{Status=[int]$r.StatusCode;Content=$s;Location=[string]$r.Headers.Location;Type=[string]$r.Content.Headers.ContentType}
    $r.Dispose(); $request.Dispose(); return $result
}
function SongXml($id,$name,$plays='<Plays>0</Plays>') { return "<Song xmlns:xsi=`"http://www.w3.org/2001/XMLSchema-instance`"><Id>$id</Id><Name>$name</Name><Path>~/SongFiles/bensound-adventure.mp3</Path>$plays</Song>" }
$id=$null
try {
    $list=Request GET $base
    Check ($list.Status -eq 200 -and $list.Type.StartsWith('application/xml')) 'GET devuelve 200 y application/xml.'
    [xml]$songs=$list.Content
    $count=@($songs.ArrayOfSong.Song).Count
    Check ($count -ge 5) 'La API devuelve las cinco canciones de la biblioteca.'
    $list.Content | Set-Content (Join-Path $out 'GET-lista.xml') -Encoding UTF8
    $tag='REST-Test-'+[guid]::NewGuid().ToString('N').Substring(0,8)
    $created=Request POST $base (SongXml 0 $tag '<Plays xsi:nil="true"/>')
    Check ($created.Status -eq 201) 'POST devuelve 201 Created.'
    [xml]$song=$created.Content; $id=[int]$song.Song.Id
    Check ($id -gt 0 -and $created.Location.EndsWith("/api/song/$id")) 'POST devuelve el ID real y Location del nuevo recurso.'
    $created.Content | Set-Content (Join-Path $out 'POST-creado.xml') -Encoding UTF8
    $read=Request GET $created.Location
    Check ($read.Status -eq 200 -and ([xml]$read.Content).Song.Name -eq $tag) 'GET por ID recupera la canción creada.'
    Check (([xml]$read.Content).Song.Plays.nil -eq 'true') 'PLAYS nulo se conserva en XML.'
    $updated=Request PUT "$base/$id" (SongXml $id 'Prueba O&apos;Connor' '<Plays>7</Plays>')
    Check ($updated.Status -eq 204 -and !$updated.Content) 'PUT devuelve 204 sin cuerpo.'
    $read=Request GET "$base/$id"
    Check (([xml]$read.Content).Song.Name -eq "Prueba O'Connor" -and ([xml]$read.Content).Song.Plays -eq '7') 'GET confirma actualización y parámetros SQL con apóstrofe.'
    $mismatch=Request PUT "$base/$id" (SongXml ($id+1) 'ID inconsistente')
    Check ($mismatch.Status -eq 400) 'PUT con ID inconsistente devuelve 400.'
    $invalid=Request POST $base (SongXml 0 '')
    Check ($invalid.Status -eq 400) 'POST sin nombre devuelve 400.'
    $empty=Request POST $base ''
    Check ($empty.Status -eq 400) 'POST sin entidad devuelve 400.'
    $malformed=Request POST $base '<Song><Name>XML incompleto'
    Check ($malformed.Status -eq 400) 'XML malformado devuelve 400.'
    $json=Request POST $base '{"Name":"No XML"}' 'application/json'
    Check ($json.Status -eq 415) 'JSON no admitido devuelve 415.'
    $deleted=Request DELETE "$base/$id"
    Check ($deleted.Status -eq 204) 'DELETE devuelve 204.'
    Check ((Request GET "$base/$id").Status -eq 404) 'GET de canción eliminada devuelve 404.'
    Check ((Request DELETE "$base/$id").Status -eq 404) 'DELETE inexistente devuelve 404.'
    Check ((Request PUT "$base/$id" (SongXml $id 'Ya eliminada')).Status -eq 404) 'PUT inexistente devuelve 404.'
    $id=$null
    $alias=Request GET 'http://localhost:8097/api/songs'
    Check ($alias.Status -eq 200) 'Alias /api/songs disponible.'
    $page=Request GET 'http://localhost:8096/Song.aspx'
    Check ($page.Status -eq 200 -and $page.Content.Contains("$count canciones · HTTP 200")) 'Frontend deserializa XML y muestra todas las canciones en el tercer GridView.'
    Check ($page.Content.Contains('Conexión SOAP exitosa')) 'Se conserva el consumo del backend SOAP.'
    $results.Insert(0,('Ejecución real: '+[DateTimeOffset]::Now.ToString('o')))
    $results | Set-Content (Join-Path $out 'Resultado-pruebas.txt') -Encoding UTF8
    $results
} finally { if($id){$null=Request DELETE "$base/$id"}; $client.Dispose(); $handler.Dispose() }
