$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'RestaurarPaquetes.ps1')
& SqlLocalDB start MSSQLLocalDB
if($LASTEXITCODE -ne 0) { throw 'No se pudo iniciar LocalDB.' }
$c=New-Object Data.SqlClient.SqlConnection 'Data Source=(LocalDB)\MSSQLLocalDB;Initial Catalog=master;Integrated Security=True'
try {
    $c.Open()
    $sql=Get-Content (Join-Path $PSScriptRoot 'Database\01_CrearBaseLaboratorio.sql') -Raw -Encoding UTF8
    foreach($batch in [regex]::Split($sql,'(?im)^GO\s*$')) {
        if($batch.Trim()) { $cmd=$c.CreateCommand(); $cmd.CommandText=$batch; $null=$cmd.ExecuteNonQuery(); $cmd.Dispose() }
    }
} finally { $c.Dispose() }
$vswhere="${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$msbuild=& $vswhere -latest -products '*' -requires Microsoft.Component.MSBuild -find 'MSBuild\**\Bin\MSBuild.exe' | Select-Object -First 1
if(!$msbuild) { throw 'Se necesita Visual Studio con desarrollo ASP.NET y .NET Framework 4.8.' }
& $msbuild (Join-Path $PSScriptRoot 'WebApiPoliMusicRestXMLV4.csproj') /nologo /v:minimal
if($LASTEXITCODE -ne 0) { throw 'La compilación falló.' }
