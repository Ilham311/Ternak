# common/personas.sh — pick a random persona from config/pool.json.
# No jq dependency — pure awk/sh JSON extraction.
pick_persona() {
  local pool=$MODDIR/config/pool.json
  [ -f "$pool" ] || { log "pool.json missing"; return 1; }

  local count
  count=$(grep -c '"BRAND"' "$pool")
  [ "${count:-0}" -lt 1 ] && { log "pool.json has 0 entries"; return 1; }

  local seed
  seed=$(rand_dec 6)
  seed=${seed:-1}
  local idx=$(( (seed % count) + 1 ))
  log "pick_persona: idx=$idx/$count"

  awk -v want=$idx '
    BEGIN { depth=0; n=0; buf="" }
    {
      line=$0
      for (i=1; i<=length(line); i++) {
        c=substr(line,i,1)
        if (c=="{") { if (depth==0) { n++; buf="" } depth++ }
        if (depth>0) buf=buf c
        if (c=="}") { depth--; if (depth==0 && n==want) { print buf; exit } }
      }
      if (depth>0) buf=buf "\n"
    }' "$pool"
}

json_field() {
  # $1 = json blob, $2 = key
  printf '%s' "$1" | grep -o "\"$2\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" | head -1 | sed 's/.*"\([^"]*\)"$/\1/'
}
