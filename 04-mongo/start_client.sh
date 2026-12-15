#!/usr/bin/env bash

CONTAINER="mongodb_lab"
MONGO_USER="root"
MONGO_PASS="password"
AUTH_DB="admin"
DEFAULT_DB="company_db"

echo "Klient MongoDB (mongosh) -> kontener: $CONTAINER (localhost:27017)"
echo "Dane logowania: użytkownik $MONGO_USER, hasło $MONGO_PASS (authSource: $AUTH_DB)"
echo "Dostępne bazy z danych testowych: company_db, ecommerce_db"

echo
read -r -p "Naciśnij Enter, aby uruchomić mongosh..."

if ! docker ps --format '{{.Names}}' | grep -qx "$CONTAINER"; then
    echo "Kontener '$CONTAINER' nie działa. Najpierw uruchom bazę (np. ./start_mongodb.sh)."
    read -r -p "Naciśnij Enter, aby zamknąć..."
    exit 1
fi

docker exec -it "$CONTAINER" mongosh \
    -u "$MONGO_USER" \
    -p "$MONGO_PASS" \
    --authenticationDatabase "$AUTH_DB" \
    "$DEFAULT_DB" 