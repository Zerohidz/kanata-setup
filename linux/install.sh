#!/usr/bin/env bash
# keyd'i kanata ile degistirir. calistirmadan once bu dosyayi oku.
# Bu script otomatik calistirilmadi - bilincli olarak elle calistirman icin birakildi,
# cunku keyd su an aktif klavyeni yonetiyor ve gecis anlik olarak klavye davranisini degistiriyor.
set -euo pipefail

CFG_DIR="$HOME/.config/kanata"
mkdir -p "$CFG_DIR"
cp "$(dirname "$0")/../config.kbd" "$CFG_DIR/kanata.kbd"

mkdir -p "$HOME/.local/bin"
if [ ! -x "$HOME/.local/bin/kanata" ]; then
  echo "kanata binary'si $HOME/.local/bin/kanata icinde yok. Once kur:"
  echo "  yay -S kanata-bin"
  echo "veya AUR paketinden binary'yi ~/.local/bin/kanata'ya kopyala."
  exit 1
fi

if systemctl list-unit-files keyd.service &>/dev/null && systemctl list-unit-files keyd.service | grep -q keyd.service; then
  echo "keyd durduruluyor ve devre disi birakiliyor (sudo gerekiyor)..."
  sudo systemctl disable --now keyd
else
  echo "keyd zaten kurulu degil / servis yok, atlaniyor."
fi

mkdir -p "$HOME/.config/systemd/user"
cp "$(dirname "$0")/kanata.service" "$HOME/.config/systemd/user/kanata.service"
systemctl --user daemon-reload
systemctl --user enable --now kanata.service

echo "Tamam. Kontrol et: systemctl --user status kanata"
echo "Geri almak icin: systemctl --user disable --now kanata && sudo systemctl enable --now keyd"
