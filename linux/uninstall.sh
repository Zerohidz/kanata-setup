#!/usr/bin/env bash
# linux/install.sh'in tersi: kanata --user service'i kaldirir, keyd'i geri acar.
# config.kbd dosyasina dokunmaz (~/.config/kanata/kanata.kbd kalir, istersen elle sil).
set -euo pipefail

echo "kanata user service durduruluyor..."
systemctl --user disable --now kanata.service 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/kanata.service"
systemctl --user daemon-reload

if systemctl list-unit-files keyd.service 2>/dev/null | grep -q keyd.service; then
  echo "keyd geri aciliyor (sudo gerekiyor)..."
  sudo systemctl enable --now keyd
else
  echo "keyd sistemde kurulu degil, geri acilamiyor. Kurulacaksa: yay -S keyd"
fi

echo "Tamam. kanata service kaldirildi."
echo "Config dosyasi durdu: ~/.config/kanata/kanata.kbd (istersen elle sil)."
