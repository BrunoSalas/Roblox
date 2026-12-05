param([int]$n = 46, [double]$cada = 1.0, [string]$dir = "C:\Users\salas\AppData\Local\Temp\claude\s\887344803466\scratchpad\cap")
$src = @'
using System; using System.Runtime.InteropServices;
public class PW2 { [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint f);
[DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
public struct RECT { public int L,T,R,B; } }
'@
Add-Type -TypeDefinition $src; Add-Type -AssemblyName System.Drawing
New-Item -ItemType Directory -Force $dir | Out-Null
Get-ChildItem $dir -Filter *.png | Remove-Item
$p = Get-Process RobloxStudioBeta | Where-Object { $_.MainWindowTitle -like '*QueSignificaHus*' } | Select-Object -First 1
$h = $p.MainWindowHandle
$sw = [Diagnostics.Stopwatch]::StartNew()
for ($i = 0; $i -lt $n; $i++) {
  while ($sw.Elapsed.TotalSeconds -lt $i * $cada) { Start-Sleep -Milliseconds 20 }
  $r = New-Object PW2+RECT; [PW2]::GetWindowRect($h, [ref]$r) | Out-Null
  $w = $r.R - $r.L; $ht = $r.B - $r.T
  $bmp = New-Object System.Drawing.Bitmap $w, $ht; $g = [System.Drawing.Graphics]::FromImage($bmp); $hdc = $g.GetHdc()
  [PW2]::PrintWindow($h, $hdc, 2) | Out-Null; $g.ReleaseHdc($hdc)
  $bmp.Save(("{0}\c{1:D3}.png" -f $dir, $i)); $g.Dispose(); $bmp.Dispose()
}
"listo $n"
