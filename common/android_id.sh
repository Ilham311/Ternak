# common/android_id.sh — rotate per-app SSAID (settings_ssaid.xml).
# Only runs post-boot (needs /data/system/users/0 mounted).
SSAID_DB=/data/system/users/0/settings_ssaid.xml

rotate_ssaid_all() {
  local conf=$MODDIR/config/identifiers.conf
  [ -f "$SSAID_DB" ] || { log "ssaid db not present (pre-boot?) — skipping"; return 0; }
  [ -f "$conf" ] || return 0

  local pkgs
  pkgs=$(grep '^ssaid_target=' "$conf" | cut -d= -f2)
  [ -z "$pkgs" ] && { log "no ssaid_target entries"; return 0; }

  # Backup once per boot
  cp -f "$SSAID_DB" "$SSAID_DB.dyn_env.bak" 2>/dev/null

  local pkg new hit=0
  for pkg in $pkgs; do
    new=$(rand_hex 16)
    if grep -q "name=\"$pkg\"" "$SSAID_DB" 2>/dev/null; then
      # Replace value="<hex>" inside the <setting> for this package
      sed -i "s|\(name=\"$pkg\"[^/>]*value=\"\)[0-9a-fA-F]*\(\"\)|\1$new\2|" "$SSAID_DB"
      log "ssaid $pkg -> $new"
      hit=$((hit+1))
    else
      log "ssaid $pkg not registered yet (open the app once first)"
    fi
  done
  log "ssaid rotated for $hit app(s)"
}

rotate_ssaid_one() {
  local pkg=$1
  local new
  new=$(rand_hex 16)
  [ -f "$SSAID_DB" ] || return 1
  sed -i "s|\(name=\"$pkg\"[^/>]*value=\"\)[0-9a-fA-F]*\(\"\)|\1$new\2|" "$SSAID_DB"
  echo "$pkg -> $new"
}
