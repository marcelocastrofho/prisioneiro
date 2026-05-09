#!/usr/bin/env bash
set -euo pipefail
API="${API:-http://localhost:8080}"

CREATE=$(curl -sS -X POST "$API/admin/matches" -H "Content-Type: application/json")
CODE=$(printf "%s" "$CREATE" | python3 -c 'import sys,json; print(json.load(sys.stdin)["code"])')

curl -sS -X POST "$API/matches/join" -H "Content-Type: application/json" -d "{\"code\":\"$CODE\",\"playerId\":\"p1\"}" >/dev/null
curl -sS -X POST "$API/matches/join" -H "Content-Type: application/json" -d "{\"code\":\"$CODE\",\"playerId\":\"p2\"}" >/dev/null

S1=$(curl -s -o /dev/null -w "%{http_code}" -X POST "$API/matches/move" -H "Content-Type: application/json" -d "{\"code\":\"$CODE\",\"playerId\":\"p1\",\"move\":\"cooperate\"}")
S2=$(curl -s -o /dev/null -w "%{http_code}" -X POST "$API/matches/move" -H "Content-Type: application/json" -d "{\"code\":\"$CODE\",\"playerId\":\"p1\",\"move\":\"betray\"}")

echo "primeira=$S1 segunda=$S2"
test "$S1" = "200"
test "$S2" = "409"
echo "OK"
