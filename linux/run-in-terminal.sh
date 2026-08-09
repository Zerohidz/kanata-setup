#!/usr/bin/env bash
# Cift tikla/calistir: yeni bir terminal penceresi acar, icinde kanata calisir.
# Pencereyi kapatinca kanata da kapanir. run.sh'i cagirir.
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"

if command -v kitty >/dev/null; then
  exec kitty -- "$DIR/run.sh"
elif command -v foot >/dev/null; then
  exec foot "$DIR/run.sh"
elif command -v alacritty >/dev/null; then
  exec alacritty -e "$DIR/run.sh"
else
  echo "Bilinen bir terminal (kitty/foot/alacritty) bulunamadi."
  echo "Elle bir terminal ac ve icinde 'bash $DIR/run.sh' calistir."
  exit 1
fi
