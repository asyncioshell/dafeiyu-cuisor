$ErrorActionPreference='Stop'
$key='HKCU:\Control Panel\Cursors'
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
foreach($k in $defaults.Keys){
  New-ItemProperty -Path $key -Name $k -Value $defaults[$k] -PropertyType String -Force | Out-Null
}
New-ItemProperty -Path $key -Name 'CursorBaseSize' -Value 32 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $key -Name 'Scheme Source' -Value 2 -PropertyType DWord -Force | Out-Null
Set-Item -Path $key -Value 'Windows 默认'
rundll32.exe user32.dll,UpdatePerUserSystemParameters 1, True
Write-Host '[OK] 已恢复 Windows 默认光标方案。'
