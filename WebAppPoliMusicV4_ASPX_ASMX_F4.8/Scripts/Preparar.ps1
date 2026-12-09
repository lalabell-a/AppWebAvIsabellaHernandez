$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
& (Join-Path $PSScriptRoot 'DescargarCanciones.ps1')
& SqlLocalDB start MSSQLLocalDB
if ($LASTEXITCODE -ne 0) { throw 'No se pudo iniciar LocalDB.' }
$conn = New-Object System.Data.SqlClient.SqlConnection 'Data Source=(LocalDB)\MSSQLLocalDB;Initial Catalog=master;Integrated Security=True'
try {
    $conn.Open()
    $sql = Get-Content (Join-Path $root 'Database\01_CrearBaseLaboratorio.sql') -Raw -Encoding UTF8
    foreach ($batch in [regex]::Split($sql, '(?im)^GO\s*$')) {
        if ($batch.Trim()) { $cmd=$conn.CreateCommand(); $cmd.CommandText=$batch; $null=$cmd.ExecuteNonQuery(); $cmd.Dispose() }
    }
} finally { $conn.Dispose() }
$old = Join-Path (Split-Path $root) 'Lab04_WebAppNTier\WebAppPoliMusicV3'
foreach ($folder in @('SongFiles','PlaylistImages','UserImages')) {
    $target=Join-Path $root "WebAppPoliMusicV4\$folder"
    if (Test-Path (Join-Path $old $folder)) { $null=New-Item $target -ItemType Directory -Force; Copy-Item (Join-Path $old "$folder\*") $target -Recurse -Force }
}
if (!(Test-Path (Join-Path $root 'WebAppPoliMusicV4\SongFiles\bensound-adventure.mp3'))) {
    Write-Warning 'Copia SongFiles, PlaylistImages y UserImages desde V3 a WebAppPoliMusicV4. El ZIP académico las excluye.'
}
& (Join-Path $PSScriptRoot 'Compilar.ps1')
