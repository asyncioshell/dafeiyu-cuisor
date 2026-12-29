$ErrorActionPreference='Stop'
$key='HKCU:\Control Panel\Cursors'
$snapPath=Join-Path $PSScriptRoot 'before-install.json'
$defaults=@{
  AppStarting='C:\Windows\Cursors\aero_working.ani'
  Arrow='C:\Windows\Cursors\aero_arrow.cur'
  Crosshair=''
  Hand='C:\Windows\Cursors\aero_link.cur'
  Help='C:\Windows\Cursors\aero_helpsel.cur'
  IBeam=''
  No='C:\Windows\Cursors\aero_unavail.cur'
  NWPen='C:\Windows\Cursors\aero_pen.cur'
  SizeAll='C:\Windows\Cursors\aero_move.cur'
  SizeNESW='C:\Windows\Cursors\aero_nesw.cur'
  SizeNS='C:\Windows\Cursors\aero_ns.cur'
  SizeNWSE='C:\Windows\Cursors\aero_nwse.cur'
  SizeWE='C:\Windows\Cursors\aero_ew.cur'
  UpArrow='C:\Windows\Cursors\aero_up.cur'
  Wait='C:\Windows\Cursors\aero_busy.ani'
}
$applied=0
if (Test-Path $snapPath) {
  $snap=Get-Content -Raw -Encoding UTF8 $snapPath | ConvertFrom-Json
  foreach($p in $snap.PSObject.Properties){
    $name=$p.Name
    if($name -like '_*' -or [string]::IsNullOrEmpty($name)){ continue }
    $val=$p.Value
    if($val -eq $null){ continue }
    if($val -is [string] -and $val.StartsWith('%LOCALAPPDATA%',[StringComparison]::OrdinalIgnoreCase)){
      $val=Join-Path $env:LOCALAPPDATA $val.Substring(14)
    }
    if($val -is [string] -and $val -match '\.(ani|cur)$' -and -not (Test-Path $val)){
      if($defaults.ContainsKey($name)){
        Write-Host "[提示] 快照中的 $name 文件不存在，回退系统默认：$($defaults[$name])"
        $val=$defaults[$name]
      }
    }
    if($name -eq '(default)'){
      Set-Item -Path $key -Value ([string]$val)
    } else {
      $type=if($val -is [int] -or $val -is [long]){'DWord'}else{'String'}
      New-ItemProperty -Path $key -Name $name -Value $val -PropertyType $type -Force | Out-Null
    }
    $applied++
  }
} else {
  Write-Host '[提示] 未找到 before-install.json，直接恢复 Windows 默认方案。'
  foreach($k in $defaults.Keys){
    New-ItemProperty -Path $key -Name $k -Value $defaults[$k] -PropertyType String -Force | Out-Null
    $applied++
  }
  New-ItemProperty -Path $key -Name 'CursorBaseSize' -Value 32 -PropertyType DWord -Force | Out-Null
  New-ItemProperty -Path $key -Name 'Scheme Source' -Value 2 -PropertyType DWord -Force | Out-Null
  Set-Item -Path $key -Value 'Windows 默认'
}
rundll32.exe user32.dll,UpdatePerUserSystemParameters 1, True
Write-Host "[OK] 已恢复安装大肥鱼之前的方案（$applied 项）。"
