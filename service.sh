#!/system/bin/sh
# Late boot re-apply (survives updates + boot randomness).
MODDIR=${0%/*}
export MODDIR
mkdir -p /data/adb/dyn_env
LOG=$MODDIR/env-boot.log
: > $LOG
exec >> $LOG 2>&1
echo "[$(date)] service.sh start"

# Wait for boot completion (max 15 * 30s = 7.5 min)
tries=0
while [ $tries -lt 15 ]; do
  bc=$(getprop sys.boot_completed)
  [ "$bc" = "1" ] && break
  sleep 30
  tries=$((tries+1))
done
echo "boot_completed after $tries tries"

. $MODDIR/common/utils.sh
. $MODDIR/common/state.sh
. $MODDIR/common/prop_safety.sh
. $MODDIR/common/personas.sh
. $MODDIR/common/value_resolver.sh
. $MODDIR/common/android_id.sh
. $MODDIR/common/apply.sh

apply_all_from_boot
echo "[$(date)] service.sh done"
