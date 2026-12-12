#!/usr/bin/env bash

# --- Ustawienia (dostosuj do swojego docker-compose.yml) ---
SERVICE="neo4j"                # nazwa usługi w docker-compose.yml
NEO_USER="neo4j"               # użytkownik Neo4j
NEO_PASS="password"           # hasło z NEO4J_AUTH w docker-compose.yml
CYPHER_FILE="employees.cypher" # plik z danymi do załadowania
# ------------------------------------------------------------

CYPHER="docker compose exec -T $SERVICE cypher-shell -u $NEO_USER -p $NEO_PASS"

# 1. Uruchomienie kontenera
docker compose up -d
STATUS=$?
LOAD=1

if [ $STATUS -eq 0 ]; then
    # 2. Czekanie, aż Neo4j będzie gotowe przyjmować polecenia (maks. ok. 90 s)
    echo
    echo "Czekam na gotowość Neo4j..."
    READY=1
    for i in $(seq 1 30); do
        if $CYPHER "RETURN 1" >/dev/null 2>&1; then
            READY=0
            break
        fi
        sleep 3
    done

    # 3. Ładowanie danych z pliku .cypher
    if [ $READY -ne 0 ]; then
        echo "Neo4j nie odpowiada (sprawdź hasło, nazwę usługi lub logi)."
    elif [ ! -f "$CYPHER_FILE" ]; then
        echo "Nie znaleziono pliku $CYPHER_FILE w bieżącym folderze."
    else
        echo "Ładowanie danych z pliku $CYPHER_FILE..."
        $CYPHER < "$CYPHER_FILE"
        LOAD=$?
    fi
fi

# 4. Lista działających kontenerów
echo
docker ps

# 5. Komunikat końcowy
echo
if [ $STATUS -eq 0 ] && [ $LOAD -eq 0 ]; then
    echo "✅ Baza danych została uruchomiona, a dane załadowane."
else
    echo "❌ Coś poszło nie tak (baza lub ładowanie danych)."
    echo "   Sprawdź komunikaty powyżej lub logi: docker compose logs"
fi

echo
read -r -p "Naciśnij Enter, aby zamknąć..."