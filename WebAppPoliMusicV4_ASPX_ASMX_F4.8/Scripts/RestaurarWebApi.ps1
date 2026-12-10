$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
& (Join-Path $root 'WebApiPoliMusicRestXMLV4\RestaurarPaquetes.ps1')
