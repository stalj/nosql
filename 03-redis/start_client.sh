#!/usr/bin/env bash
set -u

SERVICE="redis"
CONTAINER="redis_lab"

echo "Łączenie z klientem redis-cli w usłudze '$SERVICE' (kontener: '$CONTAINER')..."
echo "Aby wyjść z konsoli Redis, wpisz: exit (lub Ctrl+D)"
echo

# Sprawdź, czy kontener działa
if ! docker compose ps --status running --services 2>/dev/null | grep -qx "$SERVICE"; then
    echo "❌ Usługa '$SERVICE' nie jest uruchomiona."
    echo "   Najpierw uruchom bazę skryptem startowym (docker compose up -d)."
    echo
    read -r -p "Naciśnij Enter, aby zamknąć..."
    exit 1
fi

# Uruchom interaktywny redis-cli (z TTY, aby działała historia i podpowiadanie)
docker compose exec "$SERVICE" redis-cli
RC=$?

if [ "$RC" -ne 0 ]; then
    echo
    echo "❌ Zakończono redis-cli z błędem (kod wyjścia: $RC)."
    read -r -p "Naciśnij Enter, aby zamknąć..."
    exit "$RC"
fi