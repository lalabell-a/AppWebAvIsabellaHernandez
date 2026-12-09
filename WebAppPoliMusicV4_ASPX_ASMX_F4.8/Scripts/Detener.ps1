$ErrorActionPreference='Stop'
$runtime=Join-Path (Split-Path $PSScriptRoot) '.runtime'
foreach($file in Get-ChildItem $runtime -Filter 'iis-*.pid' -ErrorAction SilentlyContinue) {
    $taskProcessId=[int](Get-Content $file.FullName)
    $process=Get-Process -Id $taskProcessId -ErrorAction SilentlyContinue
    if($process -and $process.ProcessName -eq 'iisexpress') { Stop-Process -Id $taskProcessId }
}
