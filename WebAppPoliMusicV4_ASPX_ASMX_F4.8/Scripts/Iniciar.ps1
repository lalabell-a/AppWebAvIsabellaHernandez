$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$runtime=Join-Path $root '.runtime'
$null=New-Item $runtime -ItemType Directory -Force
$iis=Join-Path $env:ProgramFiles 'IIS Express\iisexpress.exe'
[xml]$config=Get-Content (Join-Path $env:ProgramFiles 'IIS Express\config\templates\PersonalWebServer\applicationhost.config')
$sites=$config.configuration.'system.applicationHost'.sites
foreach($site in @($sites.site)) { $null=$sites.RemoveChild($site) }
$i=0
foreach($entry in @(@('WebServicePoliMusicV4',8095),@('WebAppPoliMusicV4',8096),@('WebApiPoliMusicRestXMLV4',8097))) {
    $i++; $site=$config.CreateElement('site'); $site.SetAttribute('name',$entry[0]); $site.SetAttribute('id',"$i")
    $app=$config.CreateElement('application'); $app.SetAttribute('path','/'); $app.SetAttribute('applicationPool','Clr4IntegratedAppPool')
    $dir=$config.CreateElement('virtualDirectory'); $dir.SetAttribute('path','/'); $dir.SetAttribute('physicalPath',(Join-Path $root $entry[0])); $null=$app.AppendChild($dir); $null=$site.AppendChild($app)
    $bindings=$config.CreateElement('bindings'); $binding=$config.CreateElement('binding'); $binding.SetAttribute('protocol','http'); $binding.SetAttribute('bindingInformation',(':<>:localhost'.Replace('<>',[string]$entry[1]))); $null=$bindings.AppendChild($binding); $null=$site.AppendChild($bindings); $null=$sites.AppendChild($site)
}
$configPath=Join-Path $runtime 'applicationhost.config'
$config.Save($configPath)
foreach ($siteId in @(1,2,3)) {
    $p=Start-Process $iis -ArgumentList @("/config:`"$configPath`"","/siteid:$siteId",'/systray:false') -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $runtime "iis-$siteId.log") -RedirectStandardError (Join-Path $runtime "iis-$siteId-error.log")
    $p.Id | Set-Content (Join-Path $runtime "iis-$siteId.pid")
}
Write-Host 'Backend: http://localhost:8095/WebServiceSong.asmx'
Write-Host 'Frontend: http://localhost:8096/Song.aspx'
Write-Host 'REST: http://localhost:8097/Help.aspx'
