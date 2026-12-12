#!/usr/bin/env bash

# 1. Uruchomienie kontenera
docker compose up -d
STATUS=$?

# 2. Lista działających kontenerów
echo
docker ps

# 3. Komunikat końcowy
echo
if [ $STATUS -eq 0 ] && [ -n "$(docker compose ps --status running -q)" ]; then
    echo "✅ Baza danych została uruchomiona."
else
    echo "❌ Baza danych się nie uruchomiła."
    echo "   Sprawdź komunikaty powyżej lub logi: docker compose logs"
fi

echo
read -r -p "Naciśnij Enter, aby zamknąć..."