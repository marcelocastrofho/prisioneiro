#!/usr/bin/env bash
set -euo pipefail

N="${1:-20}"
BASE="${BASE:-http://localhost:8080}"
DELETE_AFTER_EACH="${DELETE_AFTER_EACH:-1}"

ok=0; fail=0

rand_move() { (( RANDOM % 2 == 0 )) && echo "cooperate" || echo "betray"; }

expected_score() {
  local m1="$1" m2="$2"
  if [[ "$m1" == "cooperate" && "$m2" == "cooperate" ]]; then echo "1,1"; return; fi
  if [[ "$m1" == "betray"    && "$m2" == "betray"    ]]; then echo "5,5"; return; fi
  if [[ "$m1" == "betray"    && "$m2" == "cooperate" ]]; then echo "0,10"; return; fi
  echo "10,0"
}

for i in $(seq 1 "$N"); do
  create=$(curl -sS -X POST "$BASE/matches" -H "Content-Type: application/json" -d '{}') || { fail=$((fail+1)); continue; }
  code=$(python3 -c "import sys,json; print(json.loads(sys.argv[1])['code'])" "$create") || { fail=$((fail+1)); continue; }

  curl -sS -X POST "$BASE/matches/join" -H "Content-Type: application/json" -d "{\"code\":\"$code\",\"playerId\":\"p1\"}" >/dev/null
  curl -sS -X POST "$BASE/matches/join" -H "Content-Type: application/json" -d "{\"code\":\"$code\",\"playerId\":\"p2\"}" >/dev/null

  m1=$(rand_move); m2=$(rand_move)
  curl -sS -X POST "$BASE/matches/move" -H "Content-Type: application/json" -d "{\"code\":\"$code\",\"playerId\":\"p1\",\"move\":\"$m1\"}" >/dev/null
  curl -sS -X POST "$BASE/matches/move" -H "Content-Type: application/json" -d "{\"code\":\"$code\",\"playerId\":\"p2\",\"move\":\"$m2\"}" >/dev/null

  state=$(curl -sS "$BASE/matches/$code/state")
  exp=$(expected_score "$m1" "$m2")

  python3 -c "
import sys,json
s=json.loads(sys.argv[1]); e1,e2=map(int,sys.argv[2].split(','))
assert s['status']=='finished'
assert s['result']['p1']==e1 and s['result']['p2']==e2
" "$state" "$exp" && { ok=$((ok+1)); echo "[OK] $i/$N code=$code m1=$m1 m2=$m2"; } \
                  || { fail=$((fail+1)); echo "[FAIL] $i/$N code=$code m1=$m1 m2=$m2"; }

  [[ "$DELETE_AFTER_EACH" == "1" ]] && curl -sS -X DELETE "$BASE/matches/$code" >/dev/null || true
done

echo; echo "Resumo: OK=$ok FAIL=$fail TOTAL=$N"
