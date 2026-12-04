#!/usr/bin/env bash
# Pushes proactive forwarding flows to s1 and s2 through RESTCONF.

set -euo pipefail

ODL="${ODL:-http://127.0.0.1:8181}"
AUTH="${AUTH:-admin:admin}"
BASE="$ODL/rests/data/opendaylight-inventory:nodes"

put_flow() {
    local node=$1
    local id=$2
    local prio=$3
    local match=$4
    local out=$5
    local url="$BASE/node=$node/flow-node-inventory:table=0/flow=$id"

    local body
    body=$(cat <<EOF
{
  "flow-node-inventory:flow": [{
    "id": "$id",
    "table_id": 0,
    "priority": $prio,
    "idle-timeout": 0,
    "hard-timeout": 0,
    "match": $match,
    "instructions": {
      "instruction": [{
        "order": 0,
        "apply-actions": {
          "action": [{
            "order": 0,
            "output-action": {
              "output-node-connector": "$out",
              "max-length": 65535
            }
          }]
        }
      }]
    }
  }]
}
EOF
)

    code=$(curl -s -o /dev/null -w '%{http_code}' \
        -u "$AUTH" -X PUT \
        -H 'Content-Type: application/json' \
        -d "$body" "$url")

    echo " $node flow $id -> port $out [HTTP $code]"
}

del_flow() {
    curl -s -o /dev/null -u "$AUTH" -X DELETE \
        "$BASE/node=$1/flow-node-inventory:table=0/flow=$2"
    echo " deleted $1 flow $2"
}

arp='{"ethernet-match":{"ethernet-type":{"type":2054}}}'

mac() {
    echo "{\"ethernet-match\":{\"ethernet-destination\":{\"address\":\"00:00:00:00:00:0$1\"}}}"
}

if [ "${1:-}" = "delete" ]; then
    for node in openflow:1 openflow:2; do
        for id in arp-flood to-h1 to-h2 to-h3 to-h4; do
            del_flow "$node" "$id"
        done
    done
    exit 0
fi

echo "==> s1 (openflow:1): h1=1 h2=2 s2=3"

put_flow openflow:1 arp-flood 300 "$arp" FLOOD
put_flow openflow:1 to-h1 200 "$(mac 1)" 1
put_flow openflow:1 to-h2 200 "$(mac 2)" 2
put_flow openflow:1 to-h3 200 "$(mac 3)" 3
put_flow openflow:1 to-h4 200 "$(mac 4)" 3
put_flow openflow:1 to-h5 200 "$(mac 5)" 3

echo "==> s2 (openflow:2): h3=1 h4=2 s1=3"

put_flow openflow:2 arp-flood 300 "$arp" FLOOD
put_flow openflow:2 to-h1 200 "$(mac 1)" 4
put_flow openflow:2 to-h2 200 "$(mac 2)" 4
put_flow openflow:2 to-h3 200 "$(mac 3)" 1
put_flow openflow:2 to-h4 200 "$(mac 4)" 2
put_flow openflow:2 to-h5 200 "$(mac 5)" 3

echo "Done. HTTP 201/204 = OK."
