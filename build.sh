#!/bin/sh
set -eu

# Abhängigkeiten prüfen
for cmd in mdbook mdbook-mermaid rsync; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Fehler: '$cmd' ist nicht installiert." >&2
        exit 1
    fi
done

# Prüfen, ob wir im mdBook-Projektverzeichnis sind
if [ ! -f "book.toml" ]; then
    echo "Fehler: book.toml nicht gefunden. Bitte im Projektverzeichnis ausführen." >&2
    exit 1
fi

# Env-Datei laden & Variablen prüfen
ENV_FILE="$HOME/.geheim/geheim.env"
if [ ! -f "$ENV_FILE" ]; then
    echo "Fehler: $ENV_FILE nicht gefunden." >&2
    exit 1
fi
. "$ENV_FILE"

: "${DEPLOY_USER:?Fehler: DEPLOY_USER fehlt in $ENV_FILE}"
: "${DOMAINE:?Fehler: DOMAINE fehlt in $ENV_FILE}"

# Sauberer Neu-Build
rm -rf book
mdbook build

# Sicherheitsnetz: Abbrechen, falls book/ leer ist oder index.html fehlt
if [ -z "$(ls -A book 2>/dev/null)" ] || [ ! -f "book/index.html" ]; then
    echo "Fehler: book/ ist leer oder unvollständig. Deploy abgebrochen." >&2
    exit 1
fi

TARGET="${DEPLOY_USER}@${DOMAINE}:/var/www/wissen-ahrensburg.de/"

# 1. Trockenlauf (-c vergleicht Checksummen statt Zeitstempel)
echo "=== Trockenlauf ==="
rsync -avczn --delete book/ "$TARGET"

# 2. Bestätigung einholen
printf "\nÄnderungen so live schalten? (j/N): "
read -r ANTWORT

case "$ANTWORT" in
    [jJyY]*)
        echo "=== Live-Deploy ==="
        rsync -avcz --delete book/ "$TARGET"
        echo "Fertig!"
        ;;
    *)
        echo "Abgebrochen. Auf dem Server wurde nichts geändert."
        exit 0
        ;;
esac
