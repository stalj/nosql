#!/usr/bin/env bash

URL="http://localhost:7474"

echo "Neo4j Browser: $URL"
echo "Dane logowania: użytkownik neo4j, hasło password"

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