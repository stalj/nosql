#!/usr/bin/env bash
set -u

URL="http://localhost:5540"
REDIS_HOST="redis"
REDIS_PORT="6379"

echo "RedisInsight: $URL"
echo "Połączenie z bazą w RedisInsight: host '$REDIS_HOST' (lub 'redis_lab'), port '$REDIS_PORT', bez hasła"

echo
read -r -p "Naciśnij Enter, aby otworzyć przeglądarkę..."

if ! command -v xdg-open >/dev/null 2>&1; then
    echo "Nie znaleziono xdg-open. Otwórz adres ręcznie w przeglądarce: $URL"
    read -r -p "Naciśnij Enter, aby zamknąć..."
    exit 1
fi

# Uruchom przeglądarkę odłączoną od terminala,
# żeby zamknięcie okna terminala jej nie zabiło
if command -v setsid >/dev/null 2>&1; then
    setsid -f xdg-open "$URL" >/dev/null 2>&1
else
    nohup xdg-open "$URL" >/dev/null 2>&1 &
fi

# Daj przeglądarce chwilę na start
sleep 1