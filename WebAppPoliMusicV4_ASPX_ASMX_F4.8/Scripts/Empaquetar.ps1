param([string]$OutputDirectory=(Join-Path (Split-Path $PSScriptRoot) '..\..\Entregables-Lab05'))
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.IO.Compression
$root=(Resolve-Path (Split-Path $PSScriptRoot)).Path
$null=New-Item $OutputDirectory -ItemType Directory -Force
$output=(Resolve-Path $OutputDirectory).Path
$zipPath=Join-Path $output 'Lab05-SOAP-XML-IsabellaHernandez.zip'
if(Test-Path $zipPath) { throw "El ZIP ya existe: $zipPath. Elige otro directorio de salida para conservarlo." }
$file=[IO.File]::Open($zipPath,[IO.FileMode]::CreateNew)
$zip=New-Object IO.Compression.ZipArchive($file,[IO.Compression.ZipArchiveMode]::Create)
try {
    foreach($source in Get-ChildItem $root -File -Recurse) {
        $relative=$source.FullName.Substring($root.Length+1)
        if($relative -match '(^|\\)(bin|obj|SongFiles|PlaylistImages|UserImages|\.runtime|\.vs)(\\|$)' -or $relative -match '\.(user|suo|log)$') { continue }
        $entry=$zip.CreateEntry(('WebAppPoliMusicV4_ASPX_ASMX_F4.8/'+$relative.Replace('\','/')),[IO.Compression.CompressionLevel]::Optimal)
        $stream=$entry.Open(); $input=[IO.File]::OpenRead($source.FullName)
        try { $input.CopyTo($stream) } finally { $input.Dispose(); $stream.Dispose() }
    }
} finally { $zip.Dispose(); $file.Dispose() }
Copy-Item (Join-Path $root 'Evidencias\Song-IsabellaHernandez.png') (Join-Path $output 'Song-IsabellaHernandez.png')
Write-Host "Código: $zipPath"
Write-Host "Captura: $(Join-Path $output 'Song-IsabellaHernandez.png')"
