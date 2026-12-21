# Prompt za Claude na bratovom PC-u

Kopiraj sve ispod crte i zalijepi kao prvu poruku Claudeu (desktop aplikacija, Code) na bratovom PC-u.

---

Pomozi mi instalirati CachyOS uz Windows (dual boot) i na njemu PengVIn. To je Linux runner za Xbox Series datoteke GTA VI. Odgovaraj na hrvatskom, kratko i jasno, jer će ovo pratiti netko tko nije stručan. Na drugom PC-u smo to već napravili s tobom i sve radi. Ovo su podaci i iskustva odande.

## Pravila

- Ništa ne briši, ne formatiraj, ne smanjuj particije i ne snimaj na USB dok ti ja ne potvrdim točno koji disk i koji USB (model, veličina, serijski broj).
- Windows particije i Windowsov EFI ne diraju se. Linux ide samo u novo, prazno mjesto.
- Ako je BitLocker uključen na bilo kojem disku, prvo mi pomozi spremiti ključ za oporavak (recovery key), pa tek onda išta dalje.

## Materijali

U mom privatnom GitHub repou `saics/pengvin-upute` je sve od prije:

- `README.md`: vodič korak po korak (USB, Calamares, particije, PengVIn). Pisan je za prvi PC.
- `DRUGI-PC.md`: popis provjera za novi PC.
- `skripte/windows-priprema.ps1`: snima ISO na USB uz provjeru po serijskom broju i hashu. Uz to isključuje Fast Startup i smanjuje odabrani disk. Serijski brojevi, slovo diska i veličina su od prvog PC-a i moraju se zamijeniti.
- `skripte/provjeri-usb.ps1`: čita snimku natrag s USB-a i uspoređuje hash.
- `skripte/pengvin-setup.sh`: Linux dio. Instalira pakete i nađe igru na bilo kojem NTFS disku, pa je montira samo za čitanje u `/mnt/windows-c` (fstab, ntfs3, nofail). Zatim napiše config, pokrene Radicle, skine i izgradi PengVIn i instalira udev pravilo za DualSense. Nije testiran s `bash -n` nakon zadnje izmjene, pa ga na Linuxu prvo provjeri.

Za pristup repou instaliraj službeni GitHub CLI: zadnji release s github.com/cli/cli, windows_amd64 zip, s provjerom checksums.txt i potpisa. Pokreni `gh auth login --web`. Kod ću upisati s mobitela na github.com/login/device. Kad završimo, napravi `gh auth logout`.

## Što prvo provjeriti (samo čitanje)

1. Grafičku: mora biti AMD RDNA2 ili noviji (RX 6000/7000/9000). Inače stani i reci mi.
2. Procesor s AVX2, RAM, matičnu ploču i verziju BIOS-a. Za ploču mi reci tipku za izbornik pokretanja.
3. Sve diskove: model, serijski broj, sabirnicu, particije, slobodno mjesto i gdje je Windows (boot/system). Pokaži i koliko je velik Windowsov EFI.
4. Gdje je igra: mapa koja sadrži `game\game_scarlett_master.exe`.
5. Stanje Secure Boota, BitLockera za sve diskove i Fast Startupa (HiberbootEnabled).
6. Mrežne adaptere: Ethernet ili Wi-Fi, i ima li Wi-Fi driver u Linuxu.
7. USB stick: model, veličinu, serijski broj i što je na njemu.

Na kraju mi predloži gdje ide Linux, s procjenom veličine (bar 100 GB), i čekaj moju potvrdu.

## Što je radilo na prvom PC-u

- **Hardver:** RX 6800, Ryzen 5 5600X, 32 GB RAM-a, Gigabyte B450M (izbornik pokretanja na F12). Windows je na NVMe-u, a Linux na drugom SSD-u (Samsung 870 EVO). Disk D: je smanjen za 120 GB.
- **ISO:** CachyOS desktop 261123, https://cdn77.cachyos.org/ISO/desktop/261123/cachyos-desktop-linux-261123.iso, SHA-256 `bb9d4c4091ef6445e78f1a67052d9d3f22bdff2608f3b2e226bac99bb0b708ec`. Provjeri postoji li novija verzija na cachyos.org. Ako postoji, uzmi nju i njen `.sha256`.
- **Particije u Calamaresu (Manual partitioning), na disku za Linux:**
  - nova FAT32 particija od 2048 MiB, mount `/boot`, flag `boot`;
  - ostatak btrfs, mount `/`.
  Postojeći Windowsov EFI se ne koristi (na prvom PC-u imao je samo 200 MB). Sustav se bira tipkom za izbornik pokretanja: CachyOS ili Windows Boot Manager.
- **Prije instalacije:** Secure Boot isključen, BitLocker isključen, Fast Startup isključen. Bez isključenog Fast Startupa Linux ne može montirati NTFS na kojem je igra.
- **PengVIn:**
  - Distribuira se preko Radiclea: `rad clone --scope followed --timeout 90s --signed-refs-feature-level parent rad:z2K8fticzSEZb5PF9YDFk2GHY3V3b PengVIn && ./PengVIn/install.sh`. Mirror je git.gtahub.st/joshdude/PengVIn.
  - Treba: git, rad (paket `radicle` na CachyOS-u), cc, glslangValidator, rustup/cargo.
  - Pri prvom pokretanju gradi patched Mesa RADV. Za to trebaju python mako, pyyaml i packaging, meson, ninja, flex, bison te xcb/x11/wayland/libdrm dev paketi. Sve to `pengvin-setup.sh` već instalira.
  - Config je `~/.config/PengVIn/config.toml`: `game = "<mapa igre>"`, `[display] output = "monitor"`, `fullscreen = true`.

## Zamke na Windowsu

- Claude desktop na Windowsu virtualizira pisanje u %LOCALAPPDATA%/%APPDATA% (MSIX). Ono što mora biti u stvarnom korisničkom profilu radi preko alata za terminal (run_in_terminal), a ne iz vlastitog PowerShella.
- Moj PowerShell nije admin. Skripte s admin pravima pokreni preko terminala: `Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File','<putanja>'`. Ja kliknem Yes na UAC. Ako ga otkažem, javi mi, nemoj samo nastaviti.
- Windows PowerShell 5.1 FileStream ne otvara `\\.\PhysicalDriveN`, pa skripta koristi P/Invoke CreateFile. Kod računanja blokova koristi [long]: zbog Int32 je provjera snimke jednom pukla.
- Get-Volume ponekad USB stick prikaže kao "Fixed". Disk identificiraj preko Get-Disk: serijski broj, BusType USB, da nije boot ni system.
- Nakon snimanja ISO-a Windows možda ponudi formatiranje sticka. Treba kliknuti Cancel.

## Nakon instalacije

Kad uđem u CachyOS, instalirat ću Claude Code (`curl -fsSL https://claude.ai/install.sh | bash`) da mi pomogneš s `pengvin-setup.sh` i prvim pokretanjem PengVIna. Na kraju mi napiši kratki vodič za ovaj PC, kao README.md iz repoa, ali s njegovim diskovima i tipkama, i spremi ga u repo kao `BRAT.md`.

Kreni s provjerama.
