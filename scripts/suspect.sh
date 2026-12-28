#!/bin/bash
docker logs --since 1m clab-isp-client-a 2>/dev/null | awk '
  $1 ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/ {
    cereri[$1]++
    if ($9 == 404) erori[$1]++
  }
  END {
    for (ip in cereri)
      printf "%-16s cereri=%d  404=%d\n", ip, cereri[ip], erori[ip]
  }'