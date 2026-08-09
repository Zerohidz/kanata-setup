#!/usr/bin/env bash
# Otomatik baslamaz. Bir terminalde calistir, terminal acikken kanata calisir,
# terminali kapatinca (ya da Ctrl+C) kanata da durur. systemd servis kurmaz,
# keyd'e dokunmaz.
set -euo pipefail

CFG="$(dirname "$0")/../config.kbd"
KANATA="$HOME/.local/bin/kanata"

if [ ! -x "$KANATA" ]; then
  echo "kanata bulunamadi: $KANATA"
  echo "kur: yay -S kanata-bin  (sonra binary'yi ~/.local/bin/kanata'ya kopyala)"
  exit 1
fi

echo "kanata calisiyor (Ctrl+C ile durdur)."
echo "NOT: keyd de calisiyorsa ikisi ayni anda klavyeyi yakalamaya calisir,"
echo "     beklenmedik davranis olabilir. Test icin keyd'i gecici durdur:"
echo "       sudo systemctl stop keyd"
echo "     bitince tekrar baslat:"
echo "       sudo systemctl start keyd"
echo ""
exec "$KANATA" --cfg "$CFG" --nodelay
