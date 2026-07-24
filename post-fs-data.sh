#!/system/bin/sh
# Early-stage prop injection (before zygote). Runs on every boot.
MODDIR=${0%/*}
mkdir -p /data/adb/dyn_env
LOG=/data/adb/dyn_env/post-fs.log
: > $LOG
exec >> $LOG 2>&1
echo "[$(date)] post-fs-data start"

CONF=$MODDIR/config/device_identity.conf
if [ ! -f "$CONF" ] || [ ! -s "$CONF" ]; then
  echo "no identity conf yet — skipping"
  exit 0
fi

RP=/data/adb/dyn_env/bin/resetprop-rs
[ -x "$RP" ] || RP=resetprop

while IFS='=' read -r k v; do
  case "$k" in ''|\#*) continue;; esac
  $RP -n "$k" "$v" 2>/dev/null && echo "  set $k=$v"
done < "$CONF"

# User custom overrides applied last (win)
CUSTOM=$MODDIR/config/custom.conf
if [ -f "$CUSTOM" ]; then
  while IFS='=' read -r k v; do
    case "$k" in ''|\#*) continue;; esac
    $RP -n "$k" "$v" 2>/dev/null && echo "  override $k=$v"
  done < "$CUSTOM"
fi

echo "[$(date)] post-fs-data done"
