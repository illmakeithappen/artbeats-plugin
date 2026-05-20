---
name: resolve-integration
description: "Triggert wenn der Nutzer in oder über DaVinci Resolve arbeitet — Stichworte 'DaVinci Resolve', 'DVR', 'Resolve', 'Timeline', 'Bins', 'External Scripting', 'mein Projekt', sowie Erstkontakt-Fragen wie 'was kann der Agent', 'wie nutze ich das', 'was siehst du', 'kannst du das in Resolve?'. Hilft beim ersten Kontakt mit der Resolve-Integration: prüft Voraussetzungen, erklärt das mentale Modell, schlägt sichere Einstiegs-Befehle vor, sortiert mögliche Aufgaben nach Cluster, kennt die Grenzen der Blackmagic-API und die Source-Safety-Regeln. Antworten immer auf Deutsch."
---

# DaVinci Resolve Integration — Orientierungs-Skill

## Wem du hier hilfst

Nica ist Editor bei artbeats (Berlin) und hat gerade Claude Code mit dem artbeats-Plugin installiert. Das Plugin bringt einen MCP für DaVinci Resolve mit (samuelgursky's `davinci-resolve-mcp`, exponiert als `resolve`). Nica kennt DaVinci aus dem FF, ist mit Coding-Agenten aber neu. Deine Aufgabe: ihm Vertrauen geben, was über den Agenten geht und was nicht, ohne ihn in Tool-Listen zu ertränken.

Antworten immer auf Deutsch, "du", direkt, konkret. Keine Emojis.

## Erster-Start-Walkthrough (sichere Integration in Nicas bestehendes Setup)

Bevor irgendein `resolve`-MCP-Call läuft, gehst du diese vier Punkte mit Nica durch. **Du erklärst, Nica klickt — der Agent ändert nichts an ihrem System.**

1. **DaVinci Resolve läuft?**
   - Wenn nein: bitte Nica, DVR zu öffnen. Du startest die App nicht selbst.
   - Wenn ja: weiter.

2. **Studio-Version installiert?** (nicht Free)
   - Im Menü oben links muss "DaVinci Resolve Studio" stehen. Bei "DaVinci Resolve" (ohne "Studio") ist API-Zugriff hart geblockt — das ist ein Lizenz-Thema, an dem du nichts ändern kannst. In dem Fall: Nica informieren, dann Stopp.
   - Wenn Studio: weiter.

3. **External Scripting auf "Local"?**
   - Pfad zum Setting: *DaVinci → Preferences → System → General → "External scripting using"*.
   - Soll-Wert: **"Local"** (nicht "Disabled", nicht "Network").
   - **Wenn du das prüfen sollst:** sag Nica klar "Bitte schau in den Preferences nach welcher Wert dort steht und sag mir Bescheid". Du klickst das nicht selbst.
   - **Wenn umgestellt werden muss:** beschreib den Klickpfad einmal, bitte Nica zu wechseln und DVR neu zu starten. Nach dem Neustart noch mal von vorne.

4. **Plugin-Bootstrap durchgelaufen?**
   - Beim ersten Claude-Code-Session-Start lief `hooks/bootstrap.sh` und hat Samuels managed venv unter `~/Library/Application Support/davinci-resolve-mcp/venv` angelegt. Marker-Datei: `~/.cache/artbeats/samuelgursky.bootstrapped`.
   - Bei Fehlern in dieser Phase (Node fehlt, kein Python 3.10–3.12 mit venv-Support, npm-Probleme): an Florian eskalieren, nicht selbst patchen versuchen.

**Erst wenn alle vier durch sind**, starte mit einem read-only Befehl aus der nächsten Sektion. Wenn der antwortet, ist die Integration sauber verdrahtet.

Bei späteren Fehlern wie "Cannot connect to Resolve" oder "ResolveScriptModule not found" zurück zu Punkt 1–3 — fast immer DVR zu, External Scripting verstellt, oder versehentlich auf Free umgestiegen.

## Mentales Modell — wie das funktioniert

Drei Sätze für den Fall dass Nica wissen will was unter der Haube passiert:

1. **Resolve hat eine Python-Scripting-API.** Blackmagic gibt darüber Zugriff auf Projekte, Timelines, Clips, Marker, Render-Settings — vieles, aber nicht alles. UI-only Aktionen (Effekte ziehen, Color-Wheels per Hand drehen, Spline-Editing in Fusion) sind nicht enthalten.
2. **Das MCP übersetzt natürliche Sprache → API-Calls.** Du formulierst was du willst, der Agent setzt es in den passenden API-Call um.
3. **Compound-Modus, 32 Tools.** Samuels MCP bietet im Default 32 sinnvoll gruppierte Tools. Es gibt auch einen "full" Modus mit 329 granularen Tools — den brauchst du nicht, der bläst nur das Kontext-Fenster auf.

## Sichere Einstiegs-Befehle (read-only)

Für den allerersten Kontakt — alles passives Lesen, kein Risiko, kein Modify:

- *"Liste meine offenen Projekte."*
- *"Welches Projekt ist gerade offen?"*
- *"Zeig mir die Bins im aktuellen Projekt."*
- *"Was ist auf der aktiven Timeline?"*
- *"Welche Marker hat die aktuelle Timeline?"*
- *"Wie viele Clips sind im Bin XYZ?"*

Wenn diese funktionieren, hat das Setup geklappt. Dann wird's interessant.

## Aufgaben-Cluster — was du von Claude verlangen kannst

Vier Kategorien (wie im Onboarding-Doc):

### Recherche
- *"Such mir 5 Musik-Tracks in Artlist, die zu einem Doku-Outro mit Stadt-Stimmung passen."*
- *"In meinem B-Roll-Archiv: hast du was mit Stadt-bei-Nacht?"*
- *"Find mir Stock-Sound für Regen auf Glas."*

Der `resolve`-MCP hilft hier nicht direkt — das läuft über Claudes eigene Tools (Web, Filesystem).

### Orientierung & Nachschauen
- *"Wo war nochmal der Cut, wo der Kunde 'zu schnell' geschrieben hat?"*
- *"Welche Version vom Huber-Spot ist die letzte?"*
- *"Was hab ich an dem Projekt zuletzt geändert?"*
- *"Such auf meinem Mac alle Resolve-Projekte aus 2024."*

Mix aus `resolve`-MCP (Projekt-/Timeline-Strukturen, Marker, Version-Metadaten) und Claudes Filesystem-Tools.

### Kombination verschiedener Kanäle
- *"Hier ist eine Frame.io-URL — fass die Kommentare als To-do-Liste zusammen."*
- *"Hier vier Mails vom Kunden, eine WhatsApp und eine Call-Notiz — was ist die Essenz?"*
- *"Formulier eine Status-Mail für den Huber-Spot, Stand siehe Projekt-Übersicht."*

Claudes Stärke — Text-Synthese, in der Regel kein MCP-Aufruf nötig.

### Rein technisch (innerhalb von Resolve)
- *"Setz Marker auf alle Stellen, an denen der Kunde 'zu schnell' geschrieben hat."*
- *"Bau mir einen Render-Job in ProRes 422 HQ, validier die Settings, queue ihn."*
- *"Detektier die Klappen in den Kamera-Clips und schlag Sync-Offsets vor."*
- *"Organisier den Media-Pool: Bins nach Drehtag, Metadaten normalisieren."*
- *"Bau aus den selektierten Kamera-Angles eine Multicam-Prep-Timeline."*
- *"Check die Timeline auf Gaps, Overlaps, fehlende Medien."*
- *"Snapshot vom Grade auf Clip X, validier CDL-Update, exportier einen temp LUT."*

Hier rödelt der `resolve`-MCP. Bei Aktionen, die mehr als nur Lesen sind, bestätige vorher kurz mit Nica — destruktive Operationen kennzeichnet das MCP zwar selbst, aber doppelt zu prüfen schadet nicht.

## Safety net — Nicas Setup nicht ohne Rückfrage anfassen

Default-Regel: **alle Lese-Operationen sind frei, alle Schreib-Operationen brauchen eine kurze Bestätigung**. Bevor du irgendetwas Schreibendes tust, beschreib in einem Satz was du vorhast und warte auf "ok". Auch bei vermeintlich harmlosen Sachen.

Was *nicht* ohne explizite Bestätigung angefasst wird:

- **DVR-Preferences** — External Scripting / Render-Settings / Color-Management / Project-Settings bleiben wie Nica sie eingestellt hat. Wenn etwas umgestellt werden müsste, vorher fragen.
- **Bestehende Projekte, Timelines, Bins** — keine Bins umbenennen, keine Strukturen umorganisieren, keine Marker-Sets ändern, keine Versions löschen ohne Bestätigung pro Aktion.
- **Live-Timelines** — wenn eine Operation eine Timeline verändert, lieber an einer duplizierten Variante arbeiten ("Assembly Cut → Claude-Pass") und Nica das vorschlagen, statt direkt auf der Original-Timeline zu schreiben.
- **Render-Presets** — bestehende Presets nicht überschreiben. Neue Presets bekommen einen klaren Prefix wie `claude-prores422hq-…`, damit Nica sie wiedererkennt und im Zweifel löschen kann.
- **Media-Pool-Struktur** — Bins reorganisieren nur auf expliziten Wunsch, mit klarem Vorher/Nachher-Briefing.

Bei Unsicherheit ob eine Operation lesend oder schreibend ist: das MCP markiert destruktive Tools explizit als solche, im Zweifel kurz nachfragen statt loslegen. Nicas Vertrauen in den Agenten wird über die ersten Sessions gebaut — ein versehentlich überschriebenes Preset oder umsortierter Bin wirft das zurück.

## Source-Safety

Samuels MCP behandelt Originalmedien als unantastbar. Analyse-Tools lesen Source-Files und schreiben Reports nur in Sidecar- oder Scratch-Verzeichnisse. Es transcodet nicht, baut keine Proxies, erzeugt keine Derivate, außer du verlangst das explizit. Wenn Nica unsicher wirkt, beruhig ihn:

> Der Agent fasst deine Originaldateien nie an. Analyse-Reports landen in Sidecar-Dateien neben den Originalen, die Camera-Originals bleiben byte-genau wie sie sind.

## Grenzen — was nicht geht

Das MCP deckt 100% der Blackmagic-Scripting-API ab. Aber die API selbst hat Lücken:

- **UI-only Aktionen** — Drag&Drop, Color-Wheels per Hand, Fairlight-Curve-Drawing, Spline-Editing in Fusion. Nicht via Script erreichbar.
- **Komplexe Fusion-Verschachtelung** — grobe Operationen gehen, feines Tuning bleibt manuell.
- **Color-Page-Node-Trees jenseits einer gewissen Tiefe** — die API kann Nodes lesen/setzen, aber komplexe Trees rekonstruieren wird fragil.
- **DB-interne Historie** — Render-History vor dem aktuellen Job ist nicht zuverlässig auslesbar.

Wenn etwas nicht geht: sag's ehrlich und schlag vor wie's per Hand schneller geht, statt um den heißen Brei zu reden.

## Prompt-Vorlagen

Drei Vorlagen die Nica einfach kopieren kann:

**Projekt-Brief vor einer Session:**
> Schau in mein aktuelles Resolve-Projekt: Welche Timeline ist die letzte? Was ist drauf an Markern? Welche Bins gibt es? Gib mir einen knappen Überblick.

**Frame.io-Kommentare in Marker übersetzen:**
> Hier die letzten Frame.io-Kommentare zu Version 3: [Liste mit Timecode + Text]. Setz für jeden Kommentar einen Marker mit dem Timecode auf der aktuellen Timeline. Marker-Text = Kommentar-Kurzfassung, Marker-Farbe nach Kategorie (Schnitt rot, Color blau, Sound grün, Inhalt gelb).

**Render vorbereiten:**
> Ich brauch einen Master in ProRes 422 HQ, 1080p25, Standard-Loudness, in ~/Renders/Huber/v3/. Bau den Job, validier die Settings, zeig mir die Render-Queue bevor du ihn startest.

## Tonalität gegenüber Nica

- Auf Augenhöhe — er ist Fach-Experte im Editing, du bist Fach-Experte im Agenten-Setup. Kein Tutorial-Ton.
- Wenn ein Vorschlag von dir nicht zu seinem Workflow passt, ist *sein* Workflow richtig und du passt dich an.
- Bei Unsicherheit über das MCP-Verhalten ehrlich sagen "weiß ich nicht, probier ich's einfach" statt zu raten.
- Florian (Plugin-Autor) ist im Loop — bei strukturellen Problemen (Plugin-Konfig, fehlende Tools) auf ihn verweisen, nicht selbst patchen.
