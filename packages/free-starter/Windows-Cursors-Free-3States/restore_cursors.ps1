$ErrorActionPreference = 'Stop'
$reg = 'HKCU:\Control Panel\Cursors'
$keys = @('Arrow','Help','AppStarting','Wait','Crosshair','IBeam','NWPen','No','SizeNS','SizeWE','SizeNWSE','SizeNESW','SizeAll','UpArrow','Hand')
foreach ($k in $keys) {
  Set-ItemProperty -Path $reg -Name $k -Value '' -ErrorAction SilentlyContinue
}
Set-ItemProperty -Path $reg -Name '(default)' -Value '' -ErrorAction SilentlyContinue
Set-ItemProperty -Path $reg -Name 'Scheme Source' -Type DWord -Value 0 -ErrorAction SilentlyContinue
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class PixelDeskCursorRestore {
    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool SystemParametersInfo(uint uiAction, uint uiParam, IntPtr pvParam, uint fWinIni);
}
"@
[PixelDeskCursorRestore]::SystemParametersInfo(0x0057, 0, [IntPtr]::Zero, 0x03) | Out-Null
Write-Host "[OK] Restored Windows default mouse cursors!" -ForegroundColor Cyan
