$ErrorActionPreference = 'Stop'
$src = Split-Path -Parent $MyInvocation.MyCommand.Path
$ver = Get-Date -Format 'yyyyMMdd_HHmmss'
$baseDst = Join-Path $env:LOCALAPPDATA 'PixelDesk_Cursors_Free'
$dst = Join-Path $baseDst "pack_$ver"
New-Item -ItemType Directory -Force -Path $dst | Out-Null
Copy-Item (Join-Path $src '*.ani') -Destination $dst -Force
$reg = 'HKCU:\Control Panel\Cursors'
$map = [ordered]@{
  'Arrow' = '01_normal.ani'
  'Wait'  = '04_busy.ani'
  'Hand'  = '15_link.ani'
}
foreach ($kv in $map.GetEnumerator()) {
  Set-ItemProperty -Path $reg -Name $kv.Key -Value (Join-Path $dst $kv.Value)
}
Set-ItemProperty -Path $reg -Name '(default)' -Value 'PixelDesk Crab Free (3-State)'
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class PixelDeskFreeCursorRefresh {
    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool SystemParametersInfo(uint uiAction, uint uiParam, IntPtr pvParam, uint fWinIni);
}
"@
[PixelDeskFreeCursorRefresh]::SystemParametersInfo(0x0057, 0, [IntPtr]::Zero, 0x03) | Out-Null
Write-Host "[OK] PixelDesk Free 3-State Cursors activated! Upgrade to Pro for all 15 animated states." -ForegroundColor Green
