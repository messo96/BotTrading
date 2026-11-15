#!/bin/bash
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
cd "$DIR"

PID_FILE="$DIR/bot.pid"
LOG_FILE="$DIR/bot.log"

if [ -f "$PID_FILE" ]; then
    PID=$(cat "$PID_FILE")
    if ps -p "$PID" > /dev/null 2>&1; then
        echo "⚠️ Il bot è già in esecuzione (PID: $PID)."
        exit 0
    else
        rm -f "$PID_FILE"
    fi
fi

if [ ! -d ".venv" ]; then
    echo "⚠️ Ambiente virtuale (.venv) non trovato."
    if [ -f "$DIR/setup.sh" ]; then
        echo "🔧 Avvio configurazione automatica con setup.sh..."
        chmod +x "$DIR/setup.sh"
        "$DIR/setup.sh"
        if [ $? -ne 0 ]; then
            echo "❌ Setup non completato. Risolvi gli errori sopra prima di avviare il bot."
            exit 1
        fi
    else
        echo "❌ Ambiente virtuale non trovato! Esegui prima: python3 -m venv .venv && .venv/bin/pip install -r requirements.txt"
        exit 1
    fi
fi

echo "🚀 Avvio di BotTrading in background..."
nohup .venv/bin/python run.py > "$LOG_FILE" 2>&1 &
PID=$!
echo "$PID" > "$PID_FILE"

sleep 1
if ps -p "$PID" > /dev/null 2>&1; then
    echo "✅ Bot avviato con successo! (PID: $PID)"
    echo "📄 I log sono consultabili in tempo reale con: tail -f bot.log"
else
    echo "❌ Errore durante l'avvio del bot. Consulta il file bot.log:"
    cat "$LOG_FILE"
fi

