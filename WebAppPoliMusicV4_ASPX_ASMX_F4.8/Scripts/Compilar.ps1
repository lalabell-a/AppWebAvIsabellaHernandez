$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
& (Join-Path $PSScriptRoot 'RestaurarWebApi.ps1')
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$msbuild = & $vswhere -latest -products '*' -requires Microsoft.Component.MSBuild -find 'MSBuild\**\Bin\MSBuild.exe' | Select-Object -First 1
if (!$msbuild) { throw 'Instala Visual Studio con ASP.NET y el targeting pack .NET Framework 4.8.' }
& $msbuild (Join-Path $root 'PoliMusicV4.sln') /nologo /v:minimal /p:Configuration=Debug
if ($LASTEXITCODE -ne 0) { throw 'La compilación falló.' }
