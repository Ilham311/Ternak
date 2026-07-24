# common/apply.sh — MASTER one-click applier.
# Called from customize.sh (install), service.sh (boot), and system/bin/dynenv (runtime).

apply_all_from_install() {
  log "===== apply_all_from_install ====="
  local json
  json=$(pick_persona)
  [ -z "$json" ] && { log "pick_persona returned empty"; return 1; }

  local model brand fp
  model=$(json_field "$json" MODEL)
  brand=$(json_field "$json" BRAND)
  fp=$(json_field    "$json" FINGERPRINT)
  log "picked persona: $brand $model ($fp)"

  persona_to_conf "$json" "$MODDIR/config/device_identity.conf"
  log "wrote device_identity.conf ($(wc -l < $MODDIR/config/device_identity.conf) lines)"

  # Apply immediately (some props stick pre-reboot, most need reboot)
  resetprop_batch "$MODDIR/config/device_identity.conf"

  # Custom overrides
  if [ -f "$MODDIR/config/custom.conf" ] && [ -s "$MODDIR/config/custom.conf" ]; then
    resetprop_batch "$MODDIR/config/custom.conf"
  fi

  # Persist state
  local now
  now=$(date -Iseconds 2>/dev/null || date)
  state_write "{\"applied_at\":\"$now\",\"source\":\"install\",\"brand\":\"$brand\",\"model\":\"$model\",\"fingerprint\":\"$fp\"}"
  return 0
}

apply_all_from_boot() {
  log "===== apply_all_from_boot ====="
  local CONF=$MODDIR/config/device_identity.conf
  if [ ! -f "$CONF" ] || [ ! -s "$CONF" ]; then
    log "no conf yet — running install-mode instead"
    apply_all_from_install
    return $?
  fi

  resetprop_batch "$CONF"
  [ -f "$MODDIR/config/custom.conf" ] && resetprop_batch "$MODDIR/config/custom.conf"

  # SSAID needs the user data partition + settings service
  rotate_ssaid_all

  # Refresh state timestamp
  local now brand model fp
  now=$(date -Iseconds 2>/dev/null || date)
  brand=$(state_get brand)
  model=$(state_get model)
  fp=$(state_get fingerprint)
  state_write "{\"applied_at\":\"$now\",\"source\":\"boot\",\"brand\":\"$brand\",\"model\":\"$model\",\"fingerprint\":\"$fp\"}"
  return 0
}

regenerate_identity() {
  log "===== regenerate_identity ====="
  apply_all_from_install
}

# ============================================================
# fresh_cycle — THE one-click command untuk workflow ternak.
# Dipanggil dari `dynenv fresh`.
# Combines: pick persona baru + apply + SSAID rotate + state save.
# ============================================================
fresh_cycle() {
  log "===== fresh_cycle (one-click ternak) ====="

  # Step 1: pick persona baru + apply semua prop
  apply_all_from_install
  local rc1=$?
  if [ $rc1 -ne 0 ]; then
    log "fresh_cycle: regenerate failed (rc=$rc1)"
    return 1
  fi

  # Step 2: SSAID rotate (kalau ssaid db ada / boot completed)
  if [ -f "$SSAID_DB" ]; then
    rotate_ssaid_all
    log "fresh_cycle: ssaid rotated inline"
  else
    log "fresh_cycle: ssaid db not present — will rotate on next boot via service.sh"
  fi

  # Step 3: mark state with source=fresh_cycle (biar terlihat di 'dynenv status')
  local now brand model fp
  now=$(date -Iseconds 2>/dev/null || date)
  brand=$(state_get brand)
  model=$(state_get model)
  fp=$(state_get fingerprint)
  state_write "{\"applied_at\":\"$now\",\"source\":\"fresh_cycle\",\"brand\":\"$brand\",\"model\":\"$model\",\"fingerprint\":\"$fp\"}"

  log "fresh_cycle: OK ($brand $model)"
  return 0
}
