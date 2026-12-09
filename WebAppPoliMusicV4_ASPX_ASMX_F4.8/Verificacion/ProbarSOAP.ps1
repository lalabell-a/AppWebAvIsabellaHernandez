$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$out=Join-Path $root 'Evidencias'
$null=New-Item $out -ItemType Directory -Force
$endpoint='http://localhost:8095/WebServiceSong.asmx'
$results=New-Object System.Collections.Generic.List[string]
function Check($condition,$message) {
    if (!$condition) { throw "FALLO: $message" }
    $results.Add("OK: $message")
}
function Call-SOAP($method,$parameters='') {
    $body='<?xml version="1.0" encoding="utf-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/"><soap:Body><'+$method+' xmlns="http://tempuri.org/">'+$parameters+'</'+$method+'></soap:Body></soap:Envelope>'
    $body | Set-Content (Join-Path $out "$method-request.xml") -Encoding UTF8
    $r=Invoke-WebRequest $endpoint -Method POST -ContentType 'text/xml; charset=utf-8' -Headers @{SOAPAction='"http://tempuri.org/'+$method+'"'} -Body ([Text.Encoding]::UTF8.GetBytes($body)) -UseBasicParsing -TimeoutSec 20
    $r.Content | Set-Content (Join-Path $out "$method-response.xml") -Encoding UTF8
    return [xml]$r.Content
}
function Value($xml,$tag) { return $xml.SelectSingleNode("//*[local-name()='$tag']").InnerText }
$wsdl=Invoke-WebRequest "$endpoint`?WSDL" -UseBasicParsing -TimeoutSec 20
Check ($wsdl.StatusCode -eq 200 -and $wsdl.Content.Contains('soap:binding')) 'WSDL publica binding SOAP.'
$before=Call-SOAP 'Read'
$count=@($before.SelectNodes("//*[local-name()='Song']")).Count
$data=Call-SOAP 'ReadDataSet'
Check ($null -ne $data.SelectSingleNode("//*[local-name()='schema']")) 'ReadDataSet incluye esquema XSD.'
Check (@($data.SelectNodes("//*[local-name()='TBL_SONG']")).Count -eq $count) 'Read y ReadDataSet devuelven el mismo número de canciones.'
$tag='SOAP-Test-'+[guid]::NewGuid().ToString('N').Substring(0,8)
$id=$null
try {
    $created=Call-SOAP 'Create' "<name>$tag</name><path>~/SongFiles/bensound-adventure.mp3</path>"
    Check ((Value $created 'CreateResult') -eq '1') 'Create inserta una fila.'
    $read=Call-SOAP 'Read'
    $song=$read.SelectSingleNode("//*[local-name()='Song'][*[local-name()='Name' and text()='$tag']]")
    Check ($null -ne $song) 'Read recupera la canción creada.'
    $id=$song.SelectSingleNode("*[local-name()='Id']").InnerText
    # La comilla comprueba que el nombre se trata como dato mediante parámetros SQL.
    $updated=Call-SOAP 'Update' "<idSong>$id</idSong><name>Prueba O&apos;Connor</name><path>~/SongFiles/bensound-adventure.mp3</path>"
    Check ((Value $updated 'UpdateResult') -eq '1') 'Update modifica una fila con apóstrofe en el nombre.'
    $read=Call-SOAP 'Read'
    $song=$read.SelectSingleNode("//*[local-name()='Song'][*[local-name()='Id' and text()='$id']]")
    Check ($song.SelectSingleNode("*[local-name()='Name']").InnerText -eq "Prueba O'Connor") 'Read confirma el nombre actualizado.'
    $deleted=Call-SOAP 'Delete' "<idSong>$id</idSong>"
    Check ((Value $deleted 'DeleteResult') -eq '1') 'Delete elimina la canción de prueba.'
    $read=Call-SOAP 'Read'
    Check ($null -eq $read.SelectSingleNode("//*[local-name()='Song'][*[local-name()='Id' and text()='$id']]")) 'Read confirma la eliminación.'
    $missing=Call-SOAP 'Delete' "<idSong>$id</idSong>"
    Check ((Value $missing 'DeleteResult') -eq '0') 'Delete de un ID inexistente devuelve cero.'
    $id=$null
} finally { if($id) { $null=Call-SOAP 'Delete' "<idSong>$id</idSong>" } }
try {
    $null=Call-SOAP 'Create' '<name></name><path>~/SongFiles/test.mp3</path>'
    throw 'El servicio aceptó un nombre vacío.'
} catch [System.Net.WebException] {
    Check ([int]$_.Exception.Response.StatusCode -eq 500) 'Petición inválida devuelve HTTP 500 SOAP Fault.'
    $fault=$_.ErrorDetails.Message
    if (!$fault) { $reader=New-Object IO.StreamReader($_.Exception.Response.GetResponseStream()); $fault=$reader.ReadToEnd(); $reader.Dispose() }
    $fault | Set-Content (Join-Path $out 'Validacion-fault.xml') -Encoding UTF8
    Check ($fault.Contains('soap:Client')) 'La validación produce faultcode soap:Client.'
}
$page=Invoke-WebRequest 'http://localhost:8096/Song.aspx' -UseBasicParsing -TimeoutSec 20
Check ($page.Content.Contains('Conexión SOAP exitosa')) 'Frontend consume Read y ReadDataSet mediante el proxy SOAP.'
Check ($page.Content.Contains('PoliMusicIsabellaHernandez')) 'Frontend muestra el nombre de la estudiante.'
$audioRequest=[Net.HttpWebRequest]::Create('http://localhost:8096/SongFiles/bensound-adventure.mp3')
$audioRequest.AddRange(0,1023)
$audio=$audioRequest.GetResponse()
try { Check (([int]$audio.StatusCode -in @(200,206)) -and $audio.ContentLength -gt 0) 'El archivo MP3 está disponible por HTTP para el reproductor.' } finally { $audio.Dispose() }
$results.Insert(0,('Ejecución real: '+(Get-Date).ToString('o')))
$results | Set-Content (Join-Path $out 'Resultado-pruebas.txt') -Encoding UTF8
$results
