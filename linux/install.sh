#!/usr/bin/env bash
# keyd'i kanata ile degistirir. calistirmadan once bu dosyayi oku.
# Tekrar calistirmak guvenli: symlink ve servis dosyasi yeniden yazilir.
# ~/.dotfiles/install.sh --system bu scripti cagirir.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
CFG_DIR="$HOME/.config/kanata"
CFG="$CFG_DIR/kanata.kbd"

# Config kopyalanmaz, repodaki config.kbd'ye symlink'lenir: Linux'ta yapilan degisiklik
# dogrudan repoya duser, Windows kurulumu da ayni dosyayi kullanir.
mkdir -p "$CFG_DIR"
if [ -e "$CFG" ] && [ ! -L "$CFG" ]; then
  backup="$CFG.bak.$(date +%Y%m%d-%H%M%S)"
  echo "mevcut $CFG yedekleniyor: $backup"
  mv "$CFG" "$backup"
fi
ln -sfn "$REPO/config.kbd" "$CFG"

# binary: once eski yerel kurulum (~/.local/bin), yoksa AUR'daki kanata-bin (/usr/bin/kanata)
if [ -x "$HOME/.local/bin/kanata" ]; then
  KANATA_BIN="$HOME/.local/bin/kanata"
elif command -v kanata >/dev/null; then
  KANATA_BIN="$(command -v kanata)"
else
  echo "kanata binary'si yok. Once kur: yay -S kanata-bin"
  exit 1
fi

if systemctl list-unit-files keyd.service &>/dev/null && systemctl list-unit-files keyd.service | grep -q keyd.service; then
  echo "keyd durduruluyor ve devre disi birakiliyor (sudo gerekiyor)..."
  sudo systemctl disable --now keyd
else
  echo "keyd zaten kurulu degil / servis yok, atlaniyor."
fi

# eski user-level kanata servisi varsa kaldir (ayni klavyeyi iki servis birden grab etmesin)
if systemctl --user list-unit-files kanata.service &>/dev/null && systemctl --user list-unit-files kanata.service | grep -q kanata.service; then
  echo "eski user-level kanata servisi kaldiriliyor..."
  systemctl --user disable --now kanata.service 2>/dev/null || true
  rm -f "$HOME/.config/systemd/user/kanata.service"
  systemctl --user daemon-reload
fi

# system-level servis: root olarak calisir, boot'ta grafik oturum beklemeden baslar
sed -e "s#__KANATA_BIN__#$KANATA_BIN#" \
    -e "s#__KANATA_CFG__#$CFG#" \
    "$(dirname "$0")/kanata.service" | sudo tee /etc/systemd/system/kanata.service >/dev/null
sudo systemctl daemon-reload
sudo systemctl enable --now kanata.service

echo "Tamam. Kontrol et: systemctl status kanata"
echo "Geri almak icin: sudo systemctl disable --now kanata && sudo systemctl enable --now keyd"
