#!/bin/bash
set -e

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
cd "$DIR"

echo "============================================================"
echo "      🚀 SETUP DIPENDENZE TRADING BROKER ASSISTANT BOT      "
echo "============================================================"

# Verifica disponibilità di python3
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 non trovato nel sistema!"
    echo "   Su Raspberry Pi / Ubuntu / Debian esegui:"
    echo "   sudo apt update && sudo apt install -y python3 python3-venv python3-pip"
    exit 1
fi

PY_VERSION=$(python3 --version 2>&1)
echo "• Python di sistema: $PY_VERSION"

# Verifica se il modulo venv è disponibile
python3 -c "import venv" 2>/dev/null || {
    echo "❌ Il modulo python3-venv non è installato nel sistema!"
    echo "   Su Raspberry Pi / Ubuntu / Debian esegui:"
    echo "   sudo apt update && sudo apt install -y python3-venv python3-pip"
    exit 1
}

# Verifica o creazione file .env
if [ ! -f ".env" ]; then
    if [ -f ".env.example" ]; then
        echo "📄 Creo file .env partendo da .env.example..."
        cp .env.example .env
        echo "⚠️ Ricordati di compilare .env con il tuo TELEGRAM_BOT_TOKEN!"
    fi
fi

# Creazione ambiente virtuale se non presente
if [ ! -d ".venv" ]; then
    echo "📦 Creazione ambiente virtuale (.venv)..."
    python3 -m venv .venv
    echo "✅ Ambiente virtuale creato."
else
    echo "ℹ️ Ambiente virtuale (.venv) già esistente."
fi

# Upgrade pip e installazione dipendenze
echo "⬇️ Installazione / aggiornamento dipendenze da requirements.txt..."
.venv/bin/python -m pip install --upgrade pip
.venv/bin/pip install -r requirements.txt

echo "============================================================"
echo "✅ Setup completato con successo!"
echo "• Per avviare il bot in background: ./start.sh"
echo "• Per provarlo in console: .venv/bin/python run.py"
echo "• Per verificare lo stato: ./status.sh"
echo "• Per fermare il bot: ./stop.sh"
echo "============================================================"
