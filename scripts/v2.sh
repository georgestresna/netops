#!/bin/bash
# folosire: bash v2.sh 60
durata=${1:-60}
seq=100
declare -A pana_la
format_ip='^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$'

docker logs -f --tail 0 clab-isp-client-a | while read -r eveniment ip; do
  [[ "$eveniment" == "MOMEALA" ]] || continue
  ip=${ip%$'\r'}
  [[ "$ip" =~ $format_ip ]] || continue
  acum=$(date +%s)
  (( acum < ${pana_la[$ip]:-0} )) && continue
  pana_la[$ip]=$((acum + durata))

  docker exec clab-isp-edge1 vtysh \
    -c "configure terminal" \
    -c "pbr-map CAPCANA seq $seq" \
    -c "match src-ip $ip/32" \
    -c "set nexthop 10.99.0.2" \
    -c "exit" \
    -c "interface eth1" \
    -c "pbr-policy CAPCANA"
  echo "$(date +%T) $ip mutat in copie pentru $durata secunde"

  (
    sleep "$durata"
    docker exec clab-isp-edge1 vtysh \
      -c "configure terminal" \
      -c "no pbr-map CAPCANA seq $seq"
    echo "$(date +%T) $ip eliberat"
  ) &
  seq=$((seq + 1))
done