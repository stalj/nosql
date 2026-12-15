#!/usr/bin/env bash
set -u

# --- Ustawienia (dostosowane do docker-compose.yml w folderze redis) ---
SERVICE="redis"
REDISINSIGHT_URL="http://localhost:5540"
SEED_FILES=("ecommerce.txt" "leaderboard.txt" "platform.txt")
MAX_ATTEMPTS=30
SLEEP_SECONDS=2
# --------------------------------------------------------------------

REDIS_CLI="docker compose exec -T $SERVICE redis-cli"

# 1. Uruchomienie kontenerów Redis i RedisInsight
echo "Uruchamianie usługi '$SERVICE'..."
docker compose up -d
STATUS=$?
LOAD_OK=0

if [ "$STATUS" -eq 0 ]; then
    # 2. Czekanie, aż Redis będzie gotowy przyjmować polecenia
    echo
    echo "Czekam na gotowość Redis (maks. $((MAX_ATTEMPTS * SLEEP_SECONDS)) s)..."
    READY=1
    LAST_ERR=""

    for i in $(seq 1 "$MAX_ATTEMPTS"); do
        ERR_OUT=$($REDIS_CLI ping 2>&1)
        RC=$?
        if [ "$RC" -eq 0 ] && printf '%s\n' "$ERR_OUT" | grep -qi "PONG"; then
            echo " [próba $i/$MAX_ATTEMPTS] Redis odpowiada poprawnie (PONG)."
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

    # 3. Ładowanie plików z komendami (.txt)
    if [ "$READY" -ne 0 ]; then
        LOAD_OK=1
        echo
        echo "❌ Redis nie osiągnęło gotowości po $MAX_ATTEMPTS próbach."
        if [ -n "$LAST_ERR" ]; then
            echo "   Ostatni błąd połączenia / redis-cli:"
            printf '%s\n' "$LAST_ERR" | sed 's/^/     /'
        fi
        echo "   Sprawdź logi usługi: docker compose logs $SERVICE"
    else
        for cmd_file in "${SEED_FILES[@]}"; do
            if [ ! -f "$cmd_file" ]; then
                echo
                echo "❌ Nie znaleziono pliku '$cmd_file' w bieżącym folderze ($(pwd))."
                LOAD_OK=1
                break
            fi

            echo
            echo "Wykonywanie komend z pliku '$cmd_file'..."
            LOAD_OUT=$(grep -v -E '^[[:space:]]*(--|$)' "$cmd_file" | $REDIS_CLI 2>&1)
            RC=$?
            if [ "$RC" -eq 0 ]; then
                echo "✅ Wykonano '$cmd_file'."
                [ -n "$LOAD_OUT" ] && printf '%s\n' "$LOAD_OUT" | sed 's/^/     /'
            else
                echo "❌ Błąd podczas wykonywania '$cmd_file' (kod wyjścia: $RC):"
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
    echo "✅ Baza Redis została uruchomiona, a komendy z plików .txt wykonane."
    echo "   Redis:        localhost:6379 (kontener: redis_lab)"
    echo "   RedisInsight: $REDISINSIGHT_URL (kontener: redisinsight_lab)"
else
    echo "❌ Coś poszło nie tak (uruchomienie bazy lub ładowanie danych)."
    echo "   Sprawdź komunikaty powyżej lub logi: docker compose logs"
fi

echo
read -r -p "Naciśnij Enter, aby zamknąć..."