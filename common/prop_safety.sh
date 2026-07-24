# common/prop_safety.sh — blocklist of props that would bootloop/crash.
# Anything matching these globs is REFUSED by resetprop_batch.
BLOCKED_PROP_PATTERNS="
  ro.hardware.gpu
  ro.hardware.egl
  ro.hardware.vulkan
  ro.hardware.audio.*
  ro.hardware.camera
  ro.hardware.sensors
  ro.hardware.keystore
  ro.chipname
  ro.soc.model
  ro.soc.manufacturer
  ro.opengles.version
  ro.sf.lcd_density
  ro.sf.*
  ro.hwui.*
  ro.crypto.*
  ro.kernel.*
  ro.baseband
  persist.sys.*
  ro.bootimage.build.date*
"

is_prop_safe() {
  local p=$1
  local pat
  for pat in $BLOCKED_PROP_PATTERNS; do
    case "$p" in $pat) return 1;; esac
  done
  return 0
}
