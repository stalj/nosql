#!/usr/bin/env bash
set -u

# --- Ustawienia (dostosowane do docker-compose.yml w folderze mongo) ---
SERVICE="mongodb"
MONGO_USER="root"
MONGO_PASS="password"
AUTH_DB="admin"
SEED_FILES=("ecommerce.js" "employees.js")
MAX_ATTEMPTS=30
SLEEP_SECONDS=2
# ---------------------------------------------------------------------

MONGOSH="docker compose exec -T $SERVICE mongosh -u $MONGO_USER -p $MONGO_PASS --authenticationDatabase $AUTH_DB --quiet"

# 1. Uruchomienie kontenera MongoDB
echo "Uruchamianie usługi '$SERVICE'..."
docker compose up -d
STATUS=$?
LOAD_OK=0

if [ "$STATUS" -eq 0 ]; then
    # 2. Czekanie, aż MongoDB będzie gotowe przyjmować polecenia
    echo
    echo "Czekam na gotowość MongoDB (maks. $((MAX_ATTEMPTS * SLEEP_SECONDS)) s)..."
    READY=1
    LAST_ERR=""

    for i in $(seq 1 "$MAX_ATTEMPTS"); do
        ERR_OUT=$($MONGOSH --eval "db.runCommand({ ping: 1 })" 2>&1 >/dev/null)
        RC=$?
        if [ "$RC" -eq 0 ]; then
            echo " [próba $i/$MAX_ATTEMPTS] MongoDB odpowiada poprawnie."
            READY=0
            break
        fi

        LAST_ERR="$ERR_OUT"
        FIRST_LINE=$(printf '%s\n' "$ERR_OUT" | head -n 1)
        if [ -n "$FIRST_LINE" ]; then
            echo " [próba $i/$MAX_ATTEMPTS] Jeszcze nie gotowe: $FIRST_LINE"
        else
            echo " [próba $i/$MAX_ATTEMPTS] Jeszcze nie gotowe (kod wyjścia: $RC)..."
        fi
        sleep "$SLEEP_SECONDS"
    done

    # 3. Ładowanie plików z danymi (.js)
    if [ "$READY" -ne 0 ]; then
        LOAD_OK=1
        echo
        echo "❌ MongoDB nie osiągnęło gotowości po $MAX_ATTEMPTS próbach."
        if [ -n "$LAST_ERR" ]; then
            echo "   Ostatni błąd połączenia / mongosh:"
            printf '%s\n' "$LAST_ERR" | sed 's/^/     /'
        fi
        echo "   Sprawdź logi usługi: docker compose logs $SERVICE"
    else
        for js_file in "${SEED_FILES[@]}"; do
            if [ ! -f "$js_file" ]; then
                echo
                echo "❌ Nie znaleziono pliku '$js_file' w bieżącym folderze ($(pwd))."
                LOAD_OK=1
                break
            fi

            echo
            echo "Ładowanie danych z pliku '$js_file'..."
            LOAD_OUT=$($MONGOSH < "$js_file" 2>&1)
            RC=$?
            if [ "$RC" -eq 0 ]; then
                echo "✅ Załadowano '$js_file'."
            else
                echo "❌ Błąd podczas wykonywania '$js_file' (kod wyjścia: $RC):"
                printf '%s\n' "$LOAD_OUT" | sed 's/^/     /'
                LOAD_OK=1
            fi
        done
    fi
fi

# 4. Lista działających kontenerów
echo
docker ps

# 5. Komunikat końcowy
echo
if [ "$STATUS" -eq 0 ] && [ "$READY" -eq 0 ] && [ "$LOAD_OK" -eq 0 ]; then
    echo "✅ Baza MongoDB została uruchomiona, a dane z plików .js załadowane."
else
    echo "❌ Coś poszło nie tak (uruchomienie bazy lub ładowanie danych)."
    echo "   Sprawdź komunikaty powyżej lub logi: docker compose logs"
fi

echo
read -r -p "Naciśnij Enter, aby zamknąć..." 