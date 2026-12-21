# Cita CachyOS natrag s Kingston sticka i usporeduje s ISO-om. Nista ne mijenja.
$ErrorActionPreference = 'Stop'
$dir = 'D:\PengVIn-priprema'
$iso = Join-Path $dir 'cachyos-desktop-linux-261123.iso'
$isoSha = 'BB9D4C4091EF6445E78F1A67052D9D3F22BDFF2608F3B2E226BAC99BB0B708EC'
Start-Transcript -Path (Join-Path $dir 'provjeri-usb.log') -Append | Out-Null
Add-Type -TypeDefinition @'
using System; using System.IO; using System.Runtime.InteropServices; using Microsoft.Win32.SafeHandles;
public static class RawDiskRead {
    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    static extern SafeFileHandle CreateFile(string name, uint access, uint share, IntPtr sa, uint creation, uint flags, IntPtr template);
    public static FileStream Open(int disk) {
        var h = CreateFile(@"\\.\PhysicalDrive" + disk, 0x80000000u, 3u, IntPtr.Zero, 3u, 0u, IntPtr.Zero);
        if (h.IsInvalid) throw new IOException("Disk se ne moze otvoriti, greska " + Marshal.GetLastWin32Error());
        return new FileStream(h, FileAccess.Read, 4 * 1024 * 1024);
    }
}
'@
try {
    $disk = @(Get-Disk | Where-Object { $_.SerialNumber -and $_.SerialNumber.Trim() -eq '20447B48A95071B10050' })
    if ($disk.Count -ne 1 -or $disk[0].BusType -ne 'USB') { throw 'Kingston stick nije pronaden.' }
    $len = [long](Get-Item -LiteralPath $iso).Length
    [long]$block = 4MB
    $buf = New-Object byte[] $block
    $sha = [Security.Cryptography.SHA256]::Create()
    $rd = [RawDiskRead]::Open($disk[0].Number)
    try {
        [long]$left = $len
        while ($left -gt 0) {
            [int]$want = [math]::Min($block, $left)
            [int]$read = [math]::Ceiling($want / 512) * 512
            $got = 0; while ($got -lt $read) { $r = $rd.Read($buf, $got, $read - $got); if ($r -le 0) { throw 'Stick je kraci od ISO-a.' }; $got += $r }
            [void]$sha.TransformBlock($buf, 0, $want, $null, 0); $left -= $want
            Write-Progress -Activity 'Provjera USB-a' -PercentComplete ((1 - $left / $len) * 100)
        }
        [void]$sha.TransformFinalBlock($buf, 0, 0)
    } finally { $rd.Dispose() }
    $back = -join ($sha.Hash | ForEach-Object { $_.ToString('X2') })
    if ($back -eq $isoSha) { 'USB GOTOV: snimka je identicna ISO-u.' } else { "USB snimka se NE poklapa: $back" }
} catch { Write-Host "GRESKA: $($_.Exception.Message)" -ForegroundColor Red }
Stop-Transcript | Out-Null
Start-Sleep 3
