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

# Verifica se l'ambiente virtuale esiste ed è integro con pip
if [ -d ".venv" ]; then
    if ! .venv/bin/python -m pip --version > /dev/null 2>&1; then
        echo "⚠️ L'ambiente virtuale esistente non ha pip installato."
        echo "🔧 Tento il ripristino con ensurepip..."
        .venv/bin/python -m ensurepip --upgrade 2>/dev/null || true
    fi
    # Se pip è ancora assente, ricrea il venv da zero
    if ! .venv/bin/python -m pip --version > /dev/null 2>&1; then
        echo "♻️ Ricreo l'ambiente virtuale (.venv) da zero..."
        rm -rf .venv
    fi
fi

# Creazione ambiente virtuale se non presente
if [ ! -d ".venv" ]; then
    echo "📦 Creazione ambiente virtuale (.venv)..."
    python3 -m venv .venv || python3 -m venv --without-pip .venv
    echo "✅ Ambiente virtuale creato."
fi

# Se pip è ancora assente (comune su Raspberry Pi OS / Debian prima di installare python3-pip)
if ! .venv/bin/python -m pip --version > /dev/null 2>&1; then
    echo "🔧 Installazione di pip nell'ambiente virtuale..."
    .venv/bin/python -m ensurepip --upgrade 2>/dev/null || {
        echo "⬇️ Download di get-pip.py per installare pip nel virtualenv..."
        .venv/bin/python -c "import urllib.request; exec(urllib.request.urlopen('https://bootstrap.pypa.io/get-pip.py').read())" || {
            echo "❌ Impossibile installare pip automaticamente."
            echo "   Esegui prima: sudo apt update && sudo apt install -y python3-venv python3-pip"
            exit 1
        }
    }
fi

# Upgrade pip e installazione dipendenze
echo "⬇️ Installazione / aggiornamento dipendenze da requirements.txt..."
.venv/bin/python -m pip install --upgrade pip
.venv/bin/python -m pip install -r requirements.txt

echo "============================================================"
echo "✅ Setup completato con successo!"
echo "• Per avviare il bot in background: ./start.sh"
echo "• Per provarlo in console: .venv/bin/python run.py"
echo "• Per verificare lo stato: ./status.sh"
echo "• Per fermare il bot: ./stop.sh"
echo "============================================================"
