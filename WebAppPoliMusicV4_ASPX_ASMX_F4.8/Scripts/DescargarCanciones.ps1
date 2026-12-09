$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$folder=Join-Path $root 'WebAppPoliMusicV4\SongFiles'
$null=New-Item $folder -ItemType Directory -Force
foreach($number in 1..4) {
    $file=Join-Path $folder "soundhelix-song-$number.mp3"
    if (!(Test-Path $file)) {
        Invoke-WebRequest "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-$number.mp3" -OutFile $file -UseBasicParsing -TimeoutSec 120
    }
    if ((Get-Item $file).Length -lt 100000) { throw "Audio incompleto: $file" }
    Write-Host "Disponible: SoundHelix Song $number"
}
