# Kreni odavde: CachyOS i PengVIn na drugom PC-u

Na prvom PC-u (RX 6800) ovo je napravljeno i radi. Glavni vodič je [README.md](README.md): koraci su isti, samo se diskovi, tipke i stick razlikuju.

## Poruka za Claude na novom PC-u

Cijeli prompt sa svim podacima je u [PROMPT.md](PROMPT.md). Zalijepi ga kao prvu poruku u Claude (desktop aplikacija, Code) na tom PC-u.

## Pristup repou s tog PC-a

Repo je privatan. Claude tamo instalira GitHub CLI i pokrene prijavu. Kod koji se pojavi upišeš s mobitela na **github.com/login/device**, pod svojim računom. Kad sve završi, odjavi taj PC naredbom `gh auth logout`.

## Što Claude prvo provjerava (ništa ne mijenja)

| Provjera | Treba biti | Ako nije |
|---|---|---|
| Grafička | AMD RDNA2 ili noviji (RX 6000, 7000, 9000) | PengVIn ne radi, stani |
| Procesor | AVX2 (Ryzen 1000+, Intel 4. gen+) | Stani |
| Igra | Mapa s `game\game_scarlett_master.exe` na nekom NTFS disku | Prvo kopiraj igru |
| Mjesto za Linux | Bar 100 GB slobodnog na disku. Najbolje na disku na kojem nije Windows | Oslobodi mjesto |
| BitLocker | Isključen | Prije svega spremi ključ za oporavak, ili ga isključi |
| Secure Boot | Isključen | Isključi u BIOS-u (CachyOS ga ne podržava odmah) |
| Brzo pokretanje (Fast Startup) | Isključeno | Skripta ga isključi |
| Mreža | Kabel, ili Wi-Fi adapter koji Linux podržava | Pripremi kabel |
| Matična ploča | Model i tipka za izbornik pokretanja | Gigabyte F12, ASUS F8, MSI F11, ASRock F11 |
| USB | Stick od 4 GB ili više, smije se obrisati | Sve na njemu se briše |

## Priprema u Windowsu

`skripte/windows-priprema.ps1` je napisana za prvi PC. Prije pokretanja Claude mijenja:

- serijski broj USB sticka (`$usbSerial`) i provjeru veličine sticka;
- serijski broj diska koji se smanjuje, slovo diska i koliko se smanjuje (120 GB);
- datum i hash CachyOS ISO-a, ako se skida novija verzija.

Skripta snima ISO na stick i provjerava snimku. Uz to isključuje brzo pokretanje i smanjuje disk. `skripte/provjeri-usb.ps1` samo ponovno provjerava snimku.

## U Linuxu

Isto kao koraci 3-6 u README.md, s odabirom bratovog diska u instalaciji. `skripte/pengvin-setup.sh` radi na svakom PC-u: sam nađe igru na bilo kojem NTFS disku. Najlakše je mapu `PengVIn-priprema` (sa skriptom) staviti na disk koji Windows i Linux oba vide, kao D: na prvom PC-u.

## Save

Save s prvog PC-a nije u repou. Brat igra svoj.
