# common/utils.sh — logging, root/resetprop helpers, RNG.
LOG_DIR=/data/adb/dyn_env
mkdir -p $LOG_DIR

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >> $LOG_DIR/install.log; }

_rp_bin() {
  local RP=$LOG_DIR/bin/resetprop-rs
  [ -x "$RP" ] || RP=resetprop
  echo "$RP"
}

resetprop_kv() {
  local RP
  RP=$(_rp_bin)
  $RP -n "$1" "$2" 2>/dev/null && log "prop $1=$2"
}

resetprop_batch() {
  local file=$1
  [ -f "$file" ] || return 1
  local RP
  RP=$(_rp_bin)
  local n=0
  while IFS='=' read -r k v; do
    case "$k" in ''|\#*) continue;; esac
    is_prop_safe "$k" || { log "BLOCKED unsafe prop: $k"; continue; }
    $RP -n "$k" "$v" 2>/dev/null && n=$((n+1))
  done < "$file"
  log "resetprop_batch: applied $n props from $(basename $file)"
}

rand_hex() { local n=${1:-16}; tr -dc 'a-f0-9' </dev/urandom 2>/dev/null | head -c $n; }
rand_dec() { local n=${1:-9}; tr -dc '0-9' </dev/urandom 2>/dev/null | head -c $n; }
rand_upper_hex() { rand_hex $1 | tr 'a-f' 'A-F'; }

getprop_from_conf() {
  local key=$1
  local conf=$MODDIR/config/device_identity.conf
  [ -f "$conf" ] || return
  grep "^$key=" "$conf" | head -1 | cut -d= -f2-
}
