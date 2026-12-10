$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$packages=Join-Path $PSScriptRoot 'packages'
$null=New-Item $packages -ItemType Directory -Force
foreach($item in @(@('Microsoft.AspNet.WebApi.Core','5.2.9'),@('Microsoft.AspNet.WebApi.Client','5.2.9'),@('Microsoft.AspNet.WebApi.WebHost','5.2.9'),@('Newtonsoft.Json','13.0.3'))) {
    $id=$item[0]; $version=$item[1]; $target=Join-Path $packages "$id.$version"
    if(Test-Path (Join-Path $target 'lib')) { continue }
    $archive=Join-Path $packages "$id.$version.nupkg"
    Invoke-WebRequest "https://api.nuget.org/v3-flatcontainer/$($id.ToLowerInvariant())/$version/$($id.ToLowerInvariant()).$version.nupkg" -OutFile $archive -UseBasicParsing -TimeoutSec 90
    [IO.Compression.ZipFile]::ExtractToDirectory($archive,$target)
}
