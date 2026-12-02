#!/usr/bin/env bash
# linux/install.sh'in tersi: kanata system service'i kaldirir, keyd'i geri acar.
# config.kbd dosyasina dokunmaz (~/.config/kanata/kanata.kbd symlink olarak kalir, istersen elle sil).
set -euo pipefail

echo "kanata system service durduruluyor..."
sudo systemctl disable --now kanata.service 2>/dev/null || true
sudo rm -f /etc/systemd/system/kanata.service
sudo systemctl daemon-reload

# eski user-level servisten kalinti varsa onu da temizle
systemctl --user disable --now kanata.service 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/kanata.service"
systemctl --user daemon-reload 2>/dev/null || true

if systemctl list-unit-files keyd.service 2>/dev/null | grep -q keyd.service; then
  echo "keyd geri aciliyor (sudo gerekiyor)..."
  sudo systemctl enable --now keyd
else
  echo "keyd sistemde kurulu degil, geri acilamiyor. Kurulacaksa: yay -S keyd"
fi

echo "Tamam. kanata service kaldirildi."
echo "Config dosyasi durdu: ~/.config/kanata/kanata.kbd (istersen elle sil)."
