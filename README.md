# BetCircle 🎯

> Eine Social-Betting-App für Freundesgruppen – mit Lobbys, Join-Codes, Punktesystem und Live-Rangliste.

Gebaut als Portfolio-Projekt während meiner Ausbildung zum Applikationsentwickler.

---

## 🚀 Live Demo

**[betcircle.github.io](https://DEIN-USERNAME.github.io/betcircle)**  
*(Link nach Deployment aktualisieren)*

---

## ✨ Features

| Feature | Beschreibung |
|---|---|
| 🔐 **Auth** | Register/Login via Supabase (E-Mail + Passwort) |
| 🏟️ **Lobbys** | Gruppen erstellen, per zufälligem Code joinen (z.B. `XK-4829`) |
| 🎲 **Wetten** | Wette erstellen mit Deadline und optionalem Punkteinsatz |
| 🗳️ **Tippen** | Ja/Nein mit Live-Zähler, ein Tipp pro User |
| 🏆 **Auflösung** | Ersteller bestimmt Gewinner, Punkte werden automatisch verteilt |
| 📊 **Leaderboard** | Rangliste mit Podium, Siegquote und Punkte-Balken |
| 🌙 **Dark/Light Mode** | Toggle auf jeder Seite, gespeichert via localStorage |

---

## 🛠 Tech Stack

```
Frontend  →  Vanilla HTML / CSS / JavaScript (kein Framework)
Backend   →  Supabase (PostgreSQL + Auth + Row Level Security)
Hosting   →  GitHub Pages (Frontend) + Supabase Cloud (Backend)
```

**Bewusste Entscheidung kein Framework:** Zeigt solides Verständnis der Web-Grundlagen.  
**Supabase RLS:** Jede Datenbankabfrage ist durch Row Level Security abgesichert – User sehen nur Lobbys denen sie angehören.

---

## 📁 Projektstruktur

```
betcircle/
├── index.html              # Login / Registrierung
├── 404.html                # Fehlerseite
├── schema.sql              # Supabase Datenbankschema + RLS Policies
├── css/
│   └── style.css           # Design System (CSS Custom Properties)
├── js/
│   ├── theme.js            # Dark/Light Mode Manager (zentral)
│   └── auth.js             # Auth-Hilfsfunktionen
└── pages/
    ├── dashboard.html      # Übersicht aller Lobbys
    ├── lobby-create.html   # Neue Lobby erstellen
    ├── lobby.html          # Lobby-Detail: Wetten, Mitglieder, Tippen
    └── leaderboard.html    # Rangliste mit Podium
```

---

## ⚙️ Setup (lokal / eigene Instanz)

### 1. Supabase Projekt erstellen
1. Gehe zu [supabase.com](https://supabase.com) → neues Projekt anlegen
2. **Settings → API** → Project URL und Anon Key kopieren

### 2. Datenbank einrichten
Im Supabase Dashboard → **SQL Editor** → Inhalt von `schema.sql` einfügen und ausführen.

Das Schema legt an:
- `users` – Profile mit Punktestand
- `lobbies` – Gruppen mit Join-Code
- `lobby_members` – Mitgliedschaften
- `bets` – Wetten mit Status und Einsatz
- `bet_entries` – Tipps pro User
- `transactions` – Punkte-Log

### 3. Credentials eintragen
In jeder HTML-Datei diese zwei Zeilen anpassen:
```js
const SUPABASE_URL = 'https://DEIN-PROJECT.supabase.co';
const SUPABASE_KEY = 'DEIN-ANON-KEY';
```

> ⚠️ Den **Service Role Key** niemals im Frontend verwenden – nur der Anon Key ist sicher.

### 4. Deployment auf GitHub Pages
```bash
git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin https://github.com/DEIN-USERNAME/betcircle.git
git push -u origin main
```
Dann: GitHub Repo → **Settings → Pages → Branch: main** aktivieren.

---

## 🗺 Phasenplan (abgeschlossen)

| Phase | Inhalt | Status |
|---|---|---|
| 1 | Projektstruktur, Supabase Auth, Dashboard-Grundgerüst | ✅ |
| 2 | Lobbys erstellen, Join per Code, Mitgliederliste | ✅ |
| 3 | Wetten erstellen, Ja/Nein tippen, Live-Zähler | ✅ |
| 4 | Wetten auflösen, Punkteverteilung, Leaderboard | ✅ |
| 5 | Polish, Mobile, GitHub Pages Deployment | ✅ |

---

## 📸 Screenshots

*(Nach erstem Deployment hinzufügen)*

---

## 👤 Autor

**Mäx** – Lernender Applikationsentwickler  
Portfolio: [link] · GitHub: [link]
