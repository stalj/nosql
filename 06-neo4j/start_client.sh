#!/usr/bin/env bash

URL="http://localhost:7474"

echo "Otwieram Neo4j Browser: $URL"
echo "Dane logowania: użytkownik neo4j, hasło password"

if command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$URL" >/dev/null 2>&1 &
else
    echo "Nie znaleziono xdg-open. Otwórz adres ręcznie w przeglądarce: $URL"
fi