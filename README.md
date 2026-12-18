# CachyOS na Samsung disk, pa PengVIn

Linux ide samo u 120 GB praznog mjesta na Samsung disku. Windows i disk C: se ne diraju, a igra se iz Linuxa čita direktno s C:. Pri paljenju PC-a sustav biraš tipkom **F12**.

```
SPCC M.2 NVMe, 477 GB      [ Windows (C:) + igra, 209 GB ...................... ]  ne dira se
Samsung SSD 870 EVO, 466 GB [ D: Steam i ostalo, 346 GB ......... ][EFI][CachyOS]
                                                                    2 GB  ~118 GB
```

## Već napravljeno u Windowsu

- [x] CachyOS (desktop, 23.11.2026) skinut, provjeren hashom i snimljen na Kingston stick
- [x] Brzo pokretanje (Fast Startup) isključeno, pa Linux smije čitati C:
- [x] D: smanjen za 120 GB, a to mjesto je prazno za Linux
- [x] Secure Boot i BitLocker su već isključeni, pa ne treba ništa mijenjati
- [x] TP-Link USB Wi-Fi ima driver u Linuxu
- [x] U `D:\PengVIn-priprema` su skripta za Linux, tvoj najnoviji save (v726, 18.12.) i ove upute

## 1. Pokreni PC s USB-a

- [ ] Ostavi Kingston stick utaknut i restartaj PC.
- [ ] Čim se pojavi Gigabyte logo, stišći **F12** dok ne izađe izbornik za pokretanje.
- [ ] Odaberi **UEFI: Kingston DataTraveler Max** (onu s "UEFI").
- [ ] Na CachyOS izborniku pritisni Enter na prvu opciju. Za minutu se otvori radna površina.
- [ ] Spoji internet: ikona mreže dolje desno, pa tvoja Wi-Fi mreža. Instalacija bez interneta ne radi.

## 2. Instalacija

- [ ] U prozoru **CachyOS Hello** klikni **Launch installer**. Ako pita za boot loader, ostavi ponuđeni.
- [ ] Jezik po želji. Lokacija: **Europe / Zagreb**. Tipkovnica: **Croatian**.
- [ ] Dođeš na **Partitions**, a onda prijeđi na korak 3.

## 3. Particije: najvažniji korak

> **Gore u izborniku "Select storage device" odaberi Samsung SSD 870 EVO** (oko 465 GB, obično `/dev/sda`). Nikako SPCC/NVMe: na njemu je Windows.

- [ ] Odaberi **Manual partitioning** i Next.
- [ ] Vidjet ćeš veliku **NTFS** particiju (to je D:, oko 345 GB) i **Free Space** od oko 120 GB. NTFS ne diraj.
- [ ] Klikni **Free Space** pa **Create**: veličina **2048 MiB**, file system **FAT32**, mount point **/boot**, flag **boot**. OK.
- [ ] Klikni preostali **Free Space** pa **Create**: cijela veličina, file system **btrfs**, mount point **/**. OK.
- [ ] Ako installer predloži korištenje postojeće EFI particije s drugog diska, odbij. Koristimo novu na Samsungu.
- [ ] Desktop: **KDE Plasma**. Paketi: ostavi kako je.
- [ ] Korisnik: ime i lozinka. Uključi "Use the same password for the administrator account".
- [ ] Na **Summary** provjeri da se mijenja samo Samsung (sda) i da NTFS particija ostaje. Tek onda **Install**. Traje oko 10-20 minuta.
- [ ] Kad završi: Restart, a kad se ekran ugasi, izvuci USB.

## 4. Prvi start i biranje sustava

Nakon instalacije PC obično sam krene u CachyOS. **Za Windows** stisni F12 pri logu i odaberi **Windows Boot Manager**. Kasnije u BIOS-u (tipka Del, Boot) možeš postaviti koji se pali sam.

Igre na Windowsu (victory, VODKA) i saveovi ostaju točno kakvi su bili.

## 5. PengVIn u Linuxu

- [ ] Spoji Wi-Fi.
- [ ] Otvori **Dolphin** (mape) i lijevo klikni **Samsung**, da se D: otvori.
- [ ] Otvori **Konsole** (terminal), zalijepi ovo i pritisni Enter:

```bash
bash "/run/media/$USER/Samsung/PengVIn-priprema/pengvin-setup.sh"
```

Skripta instalira alate i spoji disk C: s igrom samo za čitanje. Zatim postavi mapu igre, skine PengVIn preko Radiclea i izgradi ga.

| Kad pita | Što upisati |
|---|---|
| `password for…` | Tvoja Linux lozinka (dok tipkaš, ništa se ne vidi, i to je normalno) |
| Radicle alias | Bilo koje ime, npr. tvoj nadimak |
| Radicle passphrase | Nova lozinka za Radicle (dvaput). Zapamti je. |

Gradnja PengVIna traje dugo (oko pola sata). Kad se PengVIn otvori i ponudi dodatne korake (Patched RADV, FSR datoteke), prihvati ih. Prvo pokretanje priprema shadere, pa ga pusti da završi.

## 6. Claude u Linuxu (preporučeno)

Iz Windowsa ne vidim Linux. Ako želiš da ti i tamo pomažem (greške, save, postavke), u Konsoleu pokreni:

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

Zatim upiši `claude`, prijavi se i napiši npr.: "Instaliram PengVIn, pomozi mi dovršiti. Save iz Windowsa je u ~/GTA6-save-iz-windowsa."

## Ako zapne

| Problem | Rješenje |
|---|---|
| Ne pokreće se s USB-a | F12 pa opcija s "UEFI". Ako je nema, utakni stick u stražnji USB. |
| Nema Wi-Fija | Spoji mrežni kabel (Ethernet radi odmah). |
| Installer ne vidi Free Space | Provjeri da je gore odabran Samsung, a ne NVMe. |
| Skripta kaže da ne nalazi igru | Uđi u Windows, ugasi ga normalno (Shut down), pa probaj opet. |
| Želiš natrag samo Windows | F12 i Windows Boot Manager. Linux se kasnije makne u Windowsu (Disk Management): obrišeš njegove 2 particije i proširiš D:. |

---

PengVIn je rana alpha za Linux (AMD RDNA 2/3/4) i gradi se iz koda preko Radiclea. Ove upute su napisane za tvoj PC: RX 6800, Ryzen 5 5600X, Gigabyte B450M S2H. Dimenzije particija su prema [službenom CachyOS vodiču](https://wiki.cachyos.org/installation/installation_on_root).
