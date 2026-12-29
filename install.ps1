$ErrorActionPreference='Stop'
$key='HKCU:\Control Panel\Cursors'
$src=Join-Path $PSScriptRoot 'Cursors'
$dst=Join-Path $env:LOCALAPPDATA 'DafeiyuCursors\Cursors'
$backupDir=Join-Path $PSScriptRoot 'backup'
New-Item -ItemType Directory -Force -Path $dst,$backupDir | Out-Null

# 应用前实时备份当前方案，路径归一化为 %LOCALAPPDATA%
$props=Get-ItemProperty -Path $key
$snap=[ordered]@{}
foreach($name in @('AppStarting','Arrow','ContactVisualization','Crosshair','CursorBaseSize','GestureVisualization','Hand','Help','IBeam','No','NWPen','Scheme Source','SizeAll','SizeNESW','SizeNS','SizeNWSE','SizeWE','UpArrow','Wait','Pin')){
  $v=$props.$name
  if($null -eq $v){ continue }
  if($v -is [string] -and $v.StartsWith($env:LOCALAPPDATA,[StringComparison]::OrdinalIgnoreCase)){
    $v='%LOCALAPPDATA%'+$v.Substring($env:LOCALAPPDATA.Length)
  }
  $snap[$name]=$v
}
$snapDefault=(Get-Item -Path $key).GetValue('')
if($snapDefault){ $snap['(default)']=$snapDefault }
$snap['_capturedAt']=(Get-Date).ToString('s')
$snap['_scheme']=$snapDefault
[IO.File]::WriteAllText((Join-Path $backupDir 'before-install.json'),($snap|ConvertTo-Json -Depth 4),[Text.UTF8Encoding]::new($false))
Write-Host '[备份] 已实时保存安装前的光标方案到 backup\before-install.json'

Copy-Item -Path (Join-Path $src '*.ani') -Destination $dst -Force
Copy-Item -Path (Join-Path $src '*.cur') -Destination $dst -Force
$map=@{
  Arrow='dafeiyu_arrow.ani'; Help='dafeiyu_help.cur'; AppStarting='dafeiyu_appstart.ani'
  Wait='dafeiyu_wait.ani'; Crosshair='dafeiyu_cross.cur'; IBeam='dafeiyu_ibeam.ani'
  NWPen='dafeiyu_pen.cur'; No='dafeiyu_no.cur'; SizeNS='dafeiyu_ns.ani'
  SizeWE='dafeiyu_ew.cur'; SizeNWSE='dafeiyu_nwse.ani'; SizeNESW='dafeiyu_nesw.ani'
  SizeAll='dafeiyu_all.ani'; UpArrow='dafeiyu_up.ani'; Hand='dafeiyu_hand.ani'
  Pin='dafeiyu_pin.cur'
}
foreach($role in $map.Keys){
  New-ItemProperty -Path $key -Name $role -Value (Join-Path $dst $map[$role]) -PropertyType String -Force | Out-Null
}
New-ItemProperty -Path $key -Name 'Scheme Source' -Value 2 -PropertyType DWord -Force | Out-Null
Set-Item -Path $key -Value '大肥鱼（动态）'
rundll32.exe user32.dll,UpdatePerUserSystemParameters 1, True
Write-Host '[OK] 已应用大肥鱼动态光标；恢复请双击 Restore.bat'
