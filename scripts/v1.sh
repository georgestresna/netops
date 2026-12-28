#!/bin/bash
seq=100
declare -A vazut
format_ip='^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$'

docker logs -f --tail 0 clab-isp-client-a 2>/dev/null | while read -r eveniment ip; do
  [[ "$eveniment" == "MOMEALA" ]] || continue
  ip=${ip%$'\r'}
  [[ "$ip" =~ $format_ip ]] || continue
  [[ -n "${vazut[$ip]}" ]] && continue
  vazut[$ip]=1

  echo "$(date +%T) parola falsa folosita de $ip, il mut in copie"
  docker exec clab-isp-edge1 vtysh \
    -c "configure terminal" \
    -c "pbr-map CAPCANA seq $seq" \
    -c "match src-ip $ip/32" \
    -c "set nexthop 10.99.0.2" \
    -c "exit" \
    -c "interface eth1" \
    -c "pbr-policy CAPCANA"
  seq=$((seq + 1))
done