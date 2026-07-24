# common/state.sh — persistent JSON state.
STATE=/data/adb/dyn_env/state.json

state_get() {
  [ -f $STATE ] || return 1
  grep -o "\"$1\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" $STATE | sed 's/.*"\([^"]*\)"$/\1/' | head -1
}

state_write() {
  # $1 = raw JSON body
  mkdir -p /data/adb/dyn_env
  printf '%s\n' "$1" > $STATE
  chmod 600 $STATE
}

state_print() {
  [ -f $STATE ] || { echo '{}'; return; }
  cat $STATE
}
