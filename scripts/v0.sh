#!/bin/bash
seq=100
format_ip='^([0-9]+\.[0-9]+\.[0-9]+\.[0-9]+) - '
declare -A vazut

docker logs -f --tail 0 clab-isp-client-a 2>/dev/null | while read -r linie; do
  [[ "$linie" == *"/admin-old"* ]] || continue
  [[ "$linie" =~ $format_ip ]] || continue
  ip=${BASH_REMATCH[1]}
  [[ -n "${vazut[$ip]}" ]] && continue
  vazut[$ip]=1

  echo "$(date +%T) momeala atinsa de $ip, il mut in copie"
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