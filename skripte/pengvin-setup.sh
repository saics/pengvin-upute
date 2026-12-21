#!/bin/bash
# PengVIn na CachyOS-u: alati, disk C: s igrom, Radicle i PengVIn.
# Pokreni kao svoj korisnik (ne kao root):   bash pengvin-setup.sh
# Smijes ga pokrenuti vise puta: preskace ono sto je vec gotovo.
set -euo pipefail

say() { printf '\n\033[1;36m==> %s\033[0m\n' "$1"; }
die() { printf '\n\033[1;31mGRESKA: %s\033[0m\n' "$1" >&2; exit 1; }

[[ $(id -u) != 0 ]] || die "Pokreni bez sudo, kao svoj korisnik."
command -v pacman >/dev/null || die "Ovo je za CachyOS / Arch."
here=$(cd "$(dirname "$0")" && pwd)

say "1/6 Paketi (trazit ce tvoju lozinku)"
sudo pacman -Syu --needed --noconfirm \
  git base-devel gcc glslang curl unzip python python-pip python-mako python-yaml python-packaging \
  meson ninja flex bison libxcb libx11 wayland wayland-protocols libdrm rustup radicle

say "2/6 Rust"
if ! rustup toolchain list 2>/dev/null | grep -q .; then rustup default stable; fi
rustup --version

say "3/6 Windows disk s igrom (samo za citanje)"
mnt=/mnt/windows-c
exe=game_scarlett_master.exe
# Trazi .../game/game_scarlett_master.exe do 5 mapa duboko, preskace Windows i sistemske mape.
find_game() {
  sudo find "$1" -maxdepth 5 \( -path "$1/Windows" -o -path "$1/ProgramData" -o -path "$1/\$Recycle.Bin" \
    -o -path "$1/System Volume Information" \) -prune -o -path "*/game/$exe" -type f -print -quit 2>/dev/null || true
}
game=
mountpoint -q "$mnt" && game=$(find_game "$mnt")
if [[ -z $game ]]; then
  found=
  probe=$(mktemp -d)
  while read -r dev fs; do
    [[ $fs == ntfs ]] || continue
    if sudo mount -t ntfs3 -o ro "$dev" "$probe" 2>/dev/null; then
      [[ -n $(find_game "$probe") ]] && found=$dev
      sudo umount "$probe"
    fi
    [[ -n $found ]] && break
  done < <(lsblk -rpno NAME,FSTYPE)
  rmdir "$probe"
  [[ -n $found ]] || die "Nisam nasao disk s igrom. Je li u Windowsu iskljuceno brzo pokretanje? Restartaj Windows pa probaj opet."
  uuid=$(lsblk -no UUID "$found")
  sudo mkdir -p "$mnt"
  if ! grep -q "$uuid" /etc/fstab; then
    echo "UUID=$uuid $mnt ntfs3 ro,uid=$(id -u),gid=$(id -g),nofail 0 0" | sudo tee -a /etc/fstab >/dev/null
  fi
  sudo systemctl daemon-reload
  mountpoint -q "$mnt" || sudo mount "$mnt"
  game=$(find_game "$mnt")
fi
[[ -n $game ]] || die "Igra nije na $mnt."
gamedir=$(dirname "$game")
echo "Igra: $gamedir"

say "4/6 Postavke PengVIna (mapa igre, cijeli ekran)"
cfg=${XDG_CONFIG_HOME:-$HOME/.config}/PengVIn/config.toml
if [[ ! -f $cfg ]]; then
  mkdir -p "$(dirname "$cfg")"
  cat >"$cfg" <<EOF
game = "$gamedir"

[display]
output = "monitor"
fullscreen = true
EOF
  echo "Napisano: $cfg"
else
  echo "Vec postoji: $cfg (ne diram)"
fi

say "5/6 Radicle (preko njega se skida PengVIn)"
if ! rad self >/dev/null 2>&1; then
  echo "Radicle ce pitati za ime (alias) i lozinku. Izmisli bilo koje ime, a lozinku zapamti."
  rad auth
fi
rad node status >/dev/null 2>&1 || rad node start
sleep 5

say "6/6 PengVIn: skidanje i gradnja (dugo traje, pusti ga)"
cd "$HOME"
if [[ ! -d PengVIn ]]; then
  rad clone --scope followed --timeout 90s --signed-refs-feature-level parent rad:z2K8fticzSEZb5PF9YDFk2GHY3V3b PengVIn
fi
./PengVIn/install.sh

say "DualSense (adaptivni okidaci)"
if [[ -f PengVIn/udev/70-dualsense.rules && ! -f /etc/udev/rules.d/70-dualsense.rules ]]; then
  sudo cp PengVIn/udev/70-dualsense.rules /etc/udev/rules.d/
  sudo udevadm control --reload-rules
  sudo udevadm trigger
fi

if [[ -d "$here/saves" && ! -d "$HOME/GTA6-save-iz-windowsa" ]]; then
  cp -r "$here/saves" "$HOME/GTA6-save-iz-windowsa"
  echo "Tvoj save iz Windowsa je kopiran u ~/GTA6-save-iz-windowsa (ubacuje se nakon prvog pokretanja PengVIna)."
fi

say "GOTOVO. PengVIn je u izborniku aplikacija. Prvi put ce pripremati shadere: pusti ga da zavrsi."
