#!/system/bin/sh
# =========================================================
#  Dynamic Environment v5.3.1 — One-Click Ternak
#  Runs during module install. Applies EVERYTHING before
#  the user leaves the flash screen. No WebUI required.
# =========================================================
SKIPUNZIP=0

ui_print ""
ui_print "=============================================="
ui_print "  Dynamic Environment v5.3.1 (one-click)"
ui_print "=============================================="
ui_print "- Auto-applies full device identity on install"
ui_print "- Runtime CLI: 'dynenv fresh' untuk ternak akun"
ui_print "- Zygisk native: libcam2ext.so"
ui_print ""

# --- Root manager detection ---
if [ "$KSU" = "true" ]; then
  ui_print "> Root: KernelSU"
elif [ "$APATCH" = "true" ]; then
  ui_print "> Root: APatch"
else
  ui_print "> Root: Magisk (assumed)"
fi

# --- Companion module warnings (non-fatal) ---
[ ! -d /data/adb/modules/zygisk_shamiko ] && ui_print "WARN  Shamiko not installed — DenyList Enforce ON is required"
[ ! -d /data/adb/modules/playintegrityfix ] && ui_print "WARN  PlayIntegrityFix (chiteroman) not installed"
[ ! -d /data/adb/modules/tricky_store ] && ui_print "WARN  TrickyStore not installed — STRONG will fail"

# --- Permissions ---
set_perm_recursive $MODPATH 0 0 0755 0644
set_perm_recursive $MODPATH/common 0 0 0755 0755
set_perm_recursive $MODPATH/system/bin 0 0 0755 0755
set_perm $MODPATH/customize.sh 0 0 0755
set_perm $MODPATH/service.sh 0 0 0755
set_perm $MODPATH/post-fs-data.sh 0 0 0755
set_perm $MODPATH/uninstall.sh 0 0 0755
[ -f $MODPATH/prebuilt/envctl ] && set_perm $MODPATH/prebuilt/envctl 0 0 0755

# --- resetprop-rs installation ---
mkdir -p /data/adb/dyn_env/bin
if [ -f $MODPATH/prebuilt/resetprop-rs ]; then
  cp $MODPATH/prebuilt/resetprop-rs /data/adb/dyn_env/bin/
  chmod 755 /data/adb/dyn_env/bin/resetprop-rs
  ui_print "> resetprop-rs installed"
else
  ui_print "WARN  prebuilt/resetprop-rs missing — falling back to Magisk resetprop"
fi

# --- ONE-CLICK AUTO-APPLY (install time) ---
ui_print ""
ui_print "> Running one-click auto-apply..."
export MODDIR=$MODPATH
. $MODPATH/common/utils.sh
. $MODPATH/common/state.sh
. $MODPATH/common/prop_safety.sh
. $MODPATH/common/personas.sh
. $MODPATH/common/value_resolver.sh
. $MODPATH/common/android_id.sh
. $MODPATH/common/apply.sh

apply_all_from_install
RC=$?
if [ $RC -eq 0 ]; then
  ui_print "OK   Identity generated + applied."
  ui_print "     Fingerprint: $(getprop_from_conf ro.build.fingerprint)"
  ui_print "     Serial     : $(getprop_from_conf ro.serialno)"
  ui_print "     Reboot to fully activate zygote hooks."
else
  ui_print "FAIL Apply failed (code $RC). See /data/adb/dyn_env/install.log"
fi
ui_print ""
ui_print "After reboot, cek status:"
ui_print "  adb shell dynenv status"
ui_print ""
ui_print "Untuk bikin akun baru (persona baru + SSAID rotate):"
ui_print "  adb shell dynenv fresh"
ui_print "  adb reboot"
ui_print "=============================================="
