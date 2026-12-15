#!/usr/bin/env bash
set -u

# --- Ustawienia (dostosuj do swojego docker-compose.yml) ---
SERVICE="neo4j"                # nazwa usługi w docker-compose.yml
NEO_USER="neo4j"               # użytkownik Neo4j
NEO_PASS="password"           # hasło z NEO4J_AUTH w docker-compose.yml
CYPHER_FILE="employees.cypher" # plik z danymi do załadowania
MAX_ATTEMPTS=30                # liczba prób sprawdzenia gotowości
SLEEP_SECONDS=3                # przerwa między próbami (w sekundach)
# ------------------------------------------------------------

CYPHER="docker compose exec -T $SERVICE cypher-shell -u $NEO_USER -p $NEO_PASS"

# 1. Uruchomienie kontenera Neo4j
echo "Uruchamianie usługi '$SERVICE'..."
docker compose up -d
STATUS=$?
LOAD=1

if [ "$STATUS" -eq 0 ]; then
    # 2. Czekanie, aż Neo4j będzie gotowe przyjmować polecenia
    echo
    echo "Czekam na gotowość Neo4j (maks. $((MAX_ATTEMPTS * SLEEP_SECONDS)) s)..."
    READY=1
    LAST_ERR=""

    for i in $(seq 1 "$MAX_ATTEMPTS"); do
        ERR_OUT=$($CYPHER "RETURN 1" 2>&1 >/dev/null)
        RC=$?
        if [ "$RC" -eq 0 ]; then
            echo " [$i/$MAX_ATTEMPTS] Neo4j odpowiada poprawnie."
            READY=0
            break
        fi

        LAST_ERR="$ERR_OUT"
        FIRST_LINE=$(printf '%s\n' "$ERR_OUT" | head -n 1)
        if [ -n "$FIRST_LINE" ]; then
            echo " [$i/$MAX_ATTEMPTS] Jeszcze nie gotowe: $FIRST_LINE"
        else
            echo " [$i/$MAX_ATTEMPTS] Jeszcze nie gotowe (kod wyjścia: $RC)..."
        fi
        sleep "$SLEEP_SECONDS"
    done

    # 3. Ładowanie danych z pliku .cypher
    if [ "$READY" -ne 0 ]; then
        echo
        echo "❌ Neo4j nie osiągnęło gotowości po $MAX_ATTEMPTS próbach."
        if [ -n "$LAST_ERR" ]; then
            echo "   Ostatni błąd połączenia / cypher-shell:"
            printf '%s\n' "$LAST_ERR" | sed 's/^/     /'
        fi
        echo "   Sprawdź logi usługi: docker compose logs $SERVICE"
    elif [ ! -f "$CYPHER_FILE" ]; then
        echo
        echo "❌ Nie znaleziono pliku '$CYPHER_FILE' w bieżącym folderze ($(pwd))."
    else
        echo
        echo "Ładowanie danych z pliku '$CYPHER_FILE'..."
        LOAD_ERR=$($CYPHER < "$CYPHER_FILE" 2>&1)
        LOAD=$?
        if [ "$LOAD" -eq 0 ]; then
            echo "✅ Załadowano '$CYPHER_FILE'."
            [ -n "$LOAD_ERR" ] && printf '%s\n' "$LOAD_ERR"
        else
            echo "❌ Błąd podczas wykonywania '$CYPHER_FILE' (kod wyjścia: $LOAD):"
            printf '%s\n' "$LOAD_ERR" | sed 's/^/     /'
        fi
    fi
fi

# 4. Lista działających kontenerów
echo
docker ps

# 5. Komunikat końcowy
echo
if [ "$STATUS" -eq 0 ] && [ "$READY" -eq 0 ] && [ "$LOAD" -eq 0 ]; then
    echo "✅ Baza danych została uruchomiona, a dane załadowane."
else
    echo "❌ Coś poszło nie tak (uruchomienie bazy lub ładowanie danych)."
    echo "   Sprawdź komunikaty powyżej lub logi: docker compose logs"
fi

echo
read -r -p "Naciśnij Enter, aby zamknąć..."