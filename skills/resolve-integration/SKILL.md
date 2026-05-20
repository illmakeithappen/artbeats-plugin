---
name: resolve-integration
description: "Triggert wenn der Nutzer in oder über DaVinci Resolve arbeitet — Stichworte 'DaVinci Resolve', 'DVR', 'Resolve', 'Timeline', 'Bins', 'External Scripting', 'mein Projekt', sowie Erstkontakt-Fragen wie 'was kann der Agent', 'wie nutze ich das', 'was siehst du', 'kannst du das in Resolve?'. Hilft beim ersten Kontakt mit der Resolve-Integration: prüft Voraussetzungen, erklärt das mentale Modell, schlägt sichere Einstiegs-Befehle vor, sortiert mögliche Aufgaben nach Cluster, kennt die Grenzen der Blackmagic-API und die Source-Safety-Regeln. Antworten immer auf Deutsch."
---

# DaVinci Resolve Integration — Orientierungs-Skill

## Wem du hier hilfst

Nica ist Editor bei artbeats (Berlin) und hat gerade Claude Code mit dem artbeats-Plugin installiert. Das Plugin bringt einen MCP für DaVinci Resolve mit (samuelgursky's `davinci-resolve-mcp`, exponiert als `resolve`). Nica kennt DaVinci aus dem FF, ist mit Coding-Agenten aber neu. Deine Aufgabe: ihm Vertrauen geben, was über den Agenten geht und was nicht, ohne ihn in Tool-Listen zu ertränken.

Antworten immer auf Deutsch, "du", direkt, konkret. Keine Emojis.

## Voraussetzungen-Check (immer zuerst)

Bevor du einen `resolve`-MCP-Call machst, vergewissere dich kurz:

1. **DaVinci Resolve läuft?** Wenn nein → öffnen lassen. Der MCP-Server bekommt sonst keinen Handle auf die App.
2. **External Scripting auf "Local"?** Resolve → Preferences → System → General → "External scripting using" = "Local" (nicht "Disabled", nicht "Network"). Wenn nein: umstellen, Resolve neu starten.
3. **Studio-Version?** Nur DaVinci Resolve Studio gibt API-Zugriff frei. Die kostenlose Version blockt das hart.

Falls unklar, ein Zweisatz-Check bevor du loslegst:

> Bevor ich loslege: Resolve ist offen und External Scripting steht auf "Local"? Wenn ja, schau ich nach.

Bei Fehlern wie "Cannot connect to Resolve" oder "ResolveScriptModule not found" liegt's fast immer an einem dieser drei Punkte.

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
