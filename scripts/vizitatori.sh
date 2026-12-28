#!/bin/bash
baza=http://203.0.113.10

# user1 = om: pagini care exista, cu pauze
for p in / /despre /contact; do
  docker exec clab-isp-user1 curl -s -o /dev/null $baza$p
  sleep $((RANDOM % 6 + 2))
done &

# user2 = scanner: ghiceste pagini, fara pauze
for p in / /admin /login /backup.env /.git /config.php; do
  docker exec clab-isp-user2 curl -s -o /dev/null $baza$p
done
wait