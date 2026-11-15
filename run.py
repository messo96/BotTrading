import sys
import os
import time
import logging
from pathlib import Path

# Se avviato con il python di sistema e l'ambiente virtuale (.venv) esiste,
# riesegue automaticamente lo script usando l'interprete di .venv
_venv_dir = Path(__file__).resolve().parent / ".venv"
_venv_python = _venv_dir / "bin" / "python"
if _venv_python.exists() and Path(sys.prefix).resolve() != _venv_dir.resolve():
    try:
        os.execv(str(_venv_python), [str(_venv_python)] + sys.argv)
    except Exception:
        pass

# Controllo dipendenze con messaggio guidato chiaro
try:
    from telegram.error import TimedOut, NetworkError
    from src.config import TELEGRAM_BOT_TOKEN, TELEGRAM_CHAT_ID, MORNING_BRIEFING_TIME, AFTERNOON_BRIEFING_TIME, TIMEZONE
    from src.bot import create_bot_application
except ModuleNotFoundError as e:
    print("\n" + "=" * 65)
    print(f"❌ ERRORE: Dipendenze non trovate ({e})")
    print("=" * 65)
    print("Le librerie necessarie (come python-telegram-bot) non sono installate")
    print("oppure stai usando il Python di sistema invece di quello del virtualenv.\n")
    print("👉 Sul tuo Raspberry Pi esegui semplicemente:")
    print("   ./setup.sh")
    print("\nOppure usa lo script di avvio automatico:")
    print("   ./start.sh\n")
    print("=" * 65 + "\n")
    sys.exit(1)

logging.basicConfig(
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
    level=logging.INFO
)
logger = logging.getLogger("BotTrading")

def main():
    print("=" * 60)
    print("   🚀 AVVIO TRADING BROKER ASSISTANT BOT TELEGRAM")
    print("=" * 60)

    if not TELEGRAM_BOT_TOKEN or TELEGRAM_BOT_TOKEN == "your_telegram_bot_token_here":
        print("\n❌ ERRORE: TELEGRAM_BOT_TOKEN non configurato!")
        print("\nPer far funzionare il bot:")
        print("1. Apri Telegram e cerca @BotFather")
        print("2. Invia /newbot e segui le istruzioni per dare un nome al bot")
        print("3. Copia il token HTTP API che ti viene fornito")
        print("4. Crea un file '.env' copiando '.env.example' e incolla il token:")
        print("   TELEGRAM_BOT_TOKEN=123456789:ABCdefGhIJKlmNoPQRsTUVwxyZ")
        print("5. Riavvia questo script: python run.py\n")
        sys.exit(1)

    print(f"• Fuso Orario: {TIMEZONE}")
    print(f"• Morning Briefing (Europa & Crypto): {MORNING_BRIEFING_TIME} (Lun-Ven)")
    print(f"• Afternoon Briefing (Pre-Market USA): {AFTERNOON_BRIEFING_TIME} (Lun-Ven)")
    print(f"• Chat ID predefinito per notifiche: {TELEGRAM_CHAT_ID if TELEGRAM_CHAT_ID else 'Non impostato (puoi ricavarlo con /chatid)'}")
    print("\nIn attesa di messaggi su Telegram... (Premi CTRL+C per arrestare)")
    print("-" * 60)

    retry_count = 0
    max_retries = 5

    while True:
        try:
            app = create_bot_application()
            app.run_polling(drop_pending_updates=True)
            break
        except (TimedOut, NetworkError) as net_err:
            retry_count += 1
            wait_time = min(5 * retry_count, 30)
            logger.warning(
                f"⚠️ Connessione a Telegram interrotta o lenta ({net_err}). "
                f"Nuovo tentativo ({retry_count}/{max_retries}) tra {wait_time}s..."
            )
            if retry_count >= max_retries:
                logger.error("❌ Raggiunto il limite massimo di tentativi di riconnessione.")
                sys.exit(1)
            time.sleep(wait_time)
        except KeyboardInterrupt:
            print("\n🛑 Arresto del bot da parte dell'utente...")
            break
        except Exception as e:
            logger.error(f"Errore fatale: {e}")
            sys.exit(1)

if __name__ == "__main__":
    main()
