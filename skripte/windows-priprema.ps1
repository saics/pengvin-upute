# Priprema Windowsa za CachyOS (PengVIn). Pokrece se kao administrator.
# 1) Snimi CachyOS na Kingston USB (samo taj stick, provjeren po serijskom broju) i provjeri snimku.
# 2) Iskljuci Windows "brzo pokretanje" (Fast Startup), da Linux smije citati disk C:.
# 3) Smanji D: za 120 GB i ostavi to mjesto prazno za Linux. Datoteke na D: ostaju.
$ErrorActionPreference = 'Stop'
$dir = 'D:\PengVIn-priprema'
$iso = Join-Path $dir 'cachyos-desktop-linux-261123.iso'
$isoSha = 'BB9D4C4091EF6445E78F1A67052D9D3F22BDFF2608F3B2E226BAC99BB0B708EC'
$usbSerial = '20447B48A95071B10050'
$shrinkBytes = 120GB
Start-Transcript -Path (Join-Path $dir 'windows-priprema.log') -Append | Out-Null

function Say($t) { Write-Host ''; Write-Host "==> $t" -ForegroundColor Cyan }

# Izravan pristup disku (Windows PowerShell inace ne otvara \\.\PhysicalDriveN).
Add-Type -TypeDefinition @'
using System; using System.IO; using System.Runtime.InteropServices; using Microsoft.Win32.SafeHandles;
public static class RawDisk {
    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    static extern SafeFileHandle CreateFile(string name, uint access, uint share, IntPtr sa, uint creation, uint flags, IntPtr template);
    public static FileStream Open(int disk, bool write) {
        var h = CreateFile(@"\\.\PhysicalDrive" + disk, write ? 0xC0000000u : 0x80000000u, 3u, IntPtr.Zero, 3u, write ? 0x80000000u : 0u, IntPtr.Zero);
        if (h.IsInvalid) throw new IOException("Disk se ne moze otvoriti, greska " + Marshal.GetLastWin32Error());
        return new FileStream(h, write ? FileAccess.ReadWrite : FileAccess.Read, 4 * 1024 * 1024);
    }
}
'@

Say 'Stanje sustava'
try { "Secure Boot ukljucen: $(Confirm-SecureBootUEFI)" } catch { "Secure Boot: ne moze se procitati ($($_.Exception.Message))" }
try { Get-BitLockerVolume | ForEach-Object { "BitLocker $($_.MountPoint): $($_.ProtectionStatus) $($_.VolumeStatus)" } } catch { "BitLocker: ne moze se procitati" }

# ---------- 1) USB ----------
Say '1) CachyOS na USB'
try {
    if ((Get-FileHash -LiteralPath $iso -Algorithm SHA256).Hash -ne $isoSha) { throw 'ISO nije ispravan (hash se ne poklapa).' }
    $disk = @(Get-Disk | Where-Object { $_.SerialNumber -and $_.SerialNumber.Trim() -eq $usbSerial })
    if ($disk.Count -ne 1) { throw "USB stick nije pronaden (ocekivan serijski broj $usbSerial)." }
    $disk = $disk[0]
    if ($disk.BusType -ne 'USB' -or $disk.IsBoot -or $disk.IsSystem -or $disk.Size -lt 200GB -or $disk.Size -gt 260GB) {
        throw "Disk $($disk.Number) ne izgleda kao Kingston stick: nista nije dirano."
    }
    "Stick: disk $($disk.Number) $($disk.FriendlyName) $([math]::Round($disk.Size/1GB,1)) GB"
    if ($disk.PartitionStyle -ne 'RAW') { Clear-Disk -Number $disk.Number -RemoveData -RemoveOEM -Confirm:$false }
    Start-Sleep 2
    $len = (Get-Item -LiteralPath $iso).Length
    $block = 4MB
    $buf = New-Object byte[] $block
    $src = [IO.File]::OpenRead($iso)
    $dst = [RawDisk]::Open($disk.Number, $true)
    try {
        $done = 0L
        while (($n = $src.Read($buf, 0, $block)) -gt 0) {
            if ($n % 512) { $n += 512 - ($n % 512) }   # zadnji komad poravnat na sektor
            $dst.Write($buf, 0, $n); $done += $n
            Write-Progress -Activity 'Snimanje na USB' -PercentComplete ([math]::Min(100, $done * 100 / $len))
        }
        $dst.Flush()
    } finally { $src.Dispose(); $dst.Dispose() }
    Write-Progress -Activity 'Snimanje na USB' -Completed
    Say 'Provjera snimke (citam natrag)'
    $sha = [Security.Cryptography.SHA256]::Create()
    $rd = [RawDisk]::Open($disk.Number, $false)
    try {
        $left = $len
        while ($left -gt 0) {
            $want = [int][math]::Min([long]$block, [long]$left)
            $read = [int][math]::Ceiling($want / 512) * 512
            $got = 0; while ($got -lt $read) { $r = $rd.Read($buf, $got, $read - $got); if ($r -le 0) { break }; $got += $r }
            [void]$sha.TransformBlock($buf, 0, $want, $null, 0); $left -= $want
        }
        [void]$sha.TransformFinalBlock($buf, 0, 0)
    } finally { $rd.Dispose() }
    $back = -join ($sha.Hash | ForEach-Object { $_.ToString('X2') })
    if ($back -eq $isoSha) { 'USB GOTOV: snimka je identicna ISO-u.' } else { throw "USB snimka se NE poklapa ($back)." }
    Update-HostStorageCache
} catch { Write-Host "USB GRESKA: $($_.Exception.Message)" -ForegroundColor Red }

# ---------- 2) Fast Startup ----------
Say '2) Iskljucujem brzo pokretanje (Fast Startup)'
try {
    Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' -Name HiberbootEnabled -Value 0 -Type DWord
    "Brzo pokretanje: $((Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power').HiberbootEnabled) (0 = iskljuceno)"
} catch { Write-Host "FAST STARTUP GRESKA: $($_.Exception.Message)" -ForegroundColor Red }

# ---------- 3) Smanji D: ----------
Say '3) Smanjujem D: za 120 GB'
try {
    $p = Get-Partition -DriveLetter D
    $d = Get-Disk -Number $p.DiskNumber
    if ($d.SerialNumber.Trim() -ne 'S6PYNL0Y820950B') { throw 'D: nije na Samsung disku: nista nije dirano.' }
    $free = (Get-Volume -DriveLetter D).SizeRemaining
    if ($free -lt $shrinkBytes + 50GB) { throw "Na D: je premalo slobodnog mjesta ($([math]::Round($free/1GB)) GB)." }
    $s = Get-PartitionSupportedSize -DriveLetter D
    $target = $p.Size - $shrinkBytes
    "D: sad $([math]::Round($p.Size/1GB,1)) GB, najmanje moguce $([math]::Round($s.SizeMin/1GB,1)) GB, cilj $([math]::Round($target/1GB,1)) GB"
    if ($target -lt $s.SizeMin) { throw 'Windows ne moze toliko smanjiti D: (nepomicne datoteke na kraju diska).' }
    if ($p.Size -le 400GB) { 'D: je vec smanjen, preskacem.' } else { Resize-Partition -DriveLetter D -Size $target }
    "D: sada $([math]::Round((Get-Partition -DriveLetter D).Size/1GB,1)) GB, slobodno na D: $([math]::Round((Get-Volume -DriveLetter D).SizeRemaining/1GB,1)) GB"
} catch { Write-Host "D: GRESKA: $($_.Exception.Message)" -ForegroundColor Red }

Say 'Gotovo. Ovaj prozor mozes zatvoriti.'
Stop-Transcript | Out-Null
Read-Host 'Pritisni Enter za zatvaranje'
