---
name: setup
description: Richte die lokale Arbeitsumgebung für dieses mdBook-Wiki ein und prüfe sie – mdbook + mdbook-mermaid (gleiche Major-Linie), rsync, optional npm/gh-pages, ~/.geheim/geheim.env für build.sh – und verifiziere mit einem Probe-Build. Aufrufen bei frischem Klon, neuem Rechner oder Build-Fehlern wegen fehlender Werkzeuge. Kompatibel mit Codex, Antigravity (agy) und Claude Code.
---

# Setup (lokale Arbeitsumgebung)

Bringt einen frischen Klon von `wissen-ahrensburg.de` in einen baubaren Zustand. Die Skill
**installiert und prüft nur** — sie deployt nie (Deploy: [`deploy-und-sync`](../deploy-und-sync/SKILL.md),
nur nach menschlicher Freigabe).

---

## 1. Wann wird diese Skill aufgerufen?

- Frischer Klon / neuer Rechner.
- `mdbook build` scheitert mit „command not found“ oder Preprocessor-Fehler (`mdbook-mermaid`).
- `./build.sh` bricht mit „ist nicht installiert“ oder „geheim.env nicht gefunden“ ab.
- `npm run ver` findet `gh-pages` nicht.

---

## 2. Schritt-für-Schritt

### Schritt 1: Bestandsaufnahme (nur lesen)

```bash
for cmd in cargo mdbook mdbook-mermaid rsync node npm git; do
  printf '%-15s ' "$cmd"; command -v "$cmd" >/dev/null && "$cmd" --version 2>/dev/null | head -1 || echo "FEHLT"
done
test -f book.toml && echo "Repo-Root: OK" || echo "Nicht im Repo-Root!"
```

### Schritt 2: mdBook + mdbook-mermaid (Pflicht)

Beide sind Rust-Binaries unter `~/.cargo/bin/`, **keine** npm-Abhängigkeiten.

```bash
# Rust fehlt? → https://rustup.rs (Installation durch den Menschen bestätigen lassen)
cargo install mdbook mdbook-mermaid
```

- Referenzstand: **mdBook 0.5.4** mit **mdbook-mermaid 0.17.1**.
- Beide auf derselben Major-Linie halten: mdbook-mermaid ≤ 0.14 funktioniert nur mit mdBook 0.4.x.
- Die Warnung „built against version 0.5.0 of mdbook“ ist harmlos.
- `mermaid.min.js` / `mermaid-init.js` liegen eingecheckt im Repo-Root —
  **nicht** `mdbook-mermaid install` ausführen (würde sie überschreiben).
- `~/.cargo/bin` muss im `PATH` liegen.

### Schritt 3: rsync (für `./build.sh`)

Über den Paketmanager installieren (z. B. `sudo apt install rsync`) — `sudo` nur nach Rückfrage.

### Schritt 4: npm / gh-pages (optional, nur für `npm run ver`)

```bash
npm install   # installiert den gitignorierten Dev-Dependency gh-pages
```

### Schritt 5: `~/.geheim/geheim.env` (nur für `./build.sh`)

Muss `DEPLOY_USER` und `DOMAINE` enthalten. **Nur auf Existenz der Variablen prüfen — Inhalt nie
ausgeben, nie committen, nie in Logs oder Antworten zitieren.** Fehlt die Datei, legt der Mensch sie
selbst an.

```bash
f="$HOME/.geheim/geheim.env"
test -f "$f" || echo "geheim.env FEHLT"
for v in DEPLOY_USER DOMAINE; do grep -q "^$v=" "$f" 2>/dev/null && echo "$v: gesetzt" || echo "$v: FEHLT"; done
```

### Schritt 6: Verifikation per Probe-Build

```bash
mdbook build && test -f book/index.html && echo "BUILD OK"
python3 scripts/check_wiki_conventions.py   # optional: Konventions-Check
```

Für eine Vorschau: `mdbook serve` → <http://localhost:3000>.

---

## 3. Ergebnisbericht

Kurze Tabelle: Werkzeug · gefundene Version · Status (OK / FEHLT / Versionskonflikt) · nächster
Schritt. `geheim.env` nur als „vorhanden / Variablen gesetzt“ melden, nie mit Werten.

---

## 4. Grenzen

- Kein Deploy (`./build.sh`, `npm run ver`) — das bleibt manuell und menschlich freigegeben.
- Keine systemweiten Installationen (`sudo`, rustup) ohne Rückfrage.
- Nach Änderungen an dieser Skill: `.claude/` → `.agents/` spiegeln (siehe
  [`docs/agent-notes.md`](../../../docs/agent-notes.md) §6).
