-- ============================================================
-- BetCircle – Datenbankschema Phase 1
-- Ausführen in: Supabase Dashboard → SQL Editor
-- ============================================================

-- ─── Users ──────────────────────────────────────────────────
-- Erweitert die Supabase auth.users Tabelle um Profildaten
CREATE TABLE IF NOT EXISTS public.users (
  id          UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email       TEXT NOT NULL,
  username    TEXT NOT NULL UNIQUE,
  points      INTEGER NOT NULL DEFAULT 100,
  avatar_url  TEXT,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ─── Lobbys ─────────────────────────────────────────────────
-- Wird in Phase 2 genutzt – jetzt schon anlegen
CREATE TABLE IF NOT EXISTS public.lobbies (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name        TEXT NOT NULL,
  code        TEXT NOT NULL UNIQUE,          -- z.B. "XK-4829"
  owner_id    UUID REFERENCES public.users(id) ON DELETE CASCADE,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ─── Lobby Members ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.lobby_members (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  lobby_id    UUID REFERENCES public.lobbies(id) ON DELETE CASCADE,
  user_id     UUID REFERENCES public.users(id) ON DELETE CASCADE,
  joined_at   TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(lobby_id, user_id)
);

-- ─── Bets ────────────────────────────────────────────────────
-- Wird in Phase 3 genutzt – Struktur schon definieren
CREATE TABLE IF NOT EXISTS public.bets (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  lobby_id     UUID REFERENCES public.lobbies(id) ON DELETE CASCADE,
  creator_id   UUID REFERENCES public.users(id),
  title        TEXT NOT NULL,
  description  TEXT,
  deadline     TIMESTAMPTZ,
  stake        INTEGER DEFAULT 0,           -- Einsatz in Punkten (0 = nur Spass)
  status       TEXT DEFAULT 'open'          -- open | closed | resolved
                CHECK (status IN ('open', 'closed', 'resolved')),
  winner       TEXT,                        -- Welche Option gewonnen hat
  created_at   TIMESTAMPTZ DEFAULT NOW()
);

-- ─── Bet Entries ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.bet_entries (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  bet_id     UUID REFERENCES public.bets(id) ON DELETE CASCADE,
  user_id    UUID REFERENCES public.users(id),
  choice     TEXT NOT NULL,                 -- z.B. "ja" / "nein"
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(bet_id, user_id)
);

-- ─── Transactions ─────────────────────────────────────────────
-- Punkte-Log für jede Transaktion
CREATE TABLE IF NOT EXISTS public.transactions (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID REFERENCES public.users(id),
  amount      INTEGER NOT NULL,             -- positiv = gewonnen, negativ = verloren
  reason      TEXT,                         -- z.B. "Wette gewonnen: Wer macht mehr Tore?"
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- Row Level Security (RLS)
-- ============================================================

ALTER TABLE public.users         ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lobbies       ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lobby_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bets          ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bet_entries   ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions  ENABLE ROW LEVEL SECURITY;

-- ─── Users Policies ──────────────────────────────────────────
-- Jeder kann Profile lesen (für Leaderboard etc.)
CREATE POLICY "users_select_all" ON public.users
  FOR SELECT USING (true);

-- User kann nur sein eigenes Profil updaten
CREATE POLICY "users_update_own" ON public.users
  FOR UPDATE USING (auth.uid() = id);

-- Insert nur vom eigenen User (bei Registrierung)
CREATE POLICY "users_insert_own" ON public.users
  FOR INSERT WITH CHECK (auth.uid() = id);

-- ─── Helper: Eigene Lobby-IDs ohne RLS-Rekursion ──────────────
-- SECURITY DEFINER lässt die Funktion als Owner laufen (bypassed RLS),
-- damit keine Policy sich selbst aufruft (infinite recursion).
CREATE OR REPLACE FUNCTION public.get_my_lobby_ids()
RETURNS SETOF UUID
LANGUAGE SQL SECURITY DEFINER STABLE
AS $$
  SELECT lobby_id FROM public.lobby_members WHERE user_id = auth.uid();
$$;

-- ─── Lobbys Policies ──────────────────────────────────────────
-- Nur Mitglieder können Lobby sehen
CREATE POLICY "lobbies_select_members" ON public.lobbies
  FOR SELECT USING (
    id IN (SELECT public.get_my_lobby_ids())
    OR owner_id = auth.uid()
  );

-- Eingeloggte User können Lobbys erstellen
CREATE POLICY "lobbies_insert_auth" ON public.lobbies
  FOR INSERT WITH CHECK (auth.uid() = owner_id);

-- ─── Lobby Members Policies ───────────────────────────────────
CREATE POLICY "members_select_own_lobbies" ON public.lobby_members
  FOR SELECT USING (
    lobby_id IN (SELECT public.get_my_lobby_ids())
  );

CREATE POLICY "members_insert_auth" ON public.lobby_members
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- ─── Bets Policies ────────────────────────────────────────────
CREATE POLICY "bets_select_members" ON public.bets
  FOR SELECT USING (
    lobby_id IN (SELECT public.get_my_lobby_ids())
  );

CREATE POLICY "bets_insert_members" ON public.bets
  FOR INSERT WITH CHECK (
    lobby_id IN (SELECT public.get_my_lobby_ids())
  );

-- ─── Bet Entries Policies ──────────────────────────────────────
CREATE POLICY "entries_select_members" ON public.bet_entries
  FOR SELECT USING (
    bet_id IN (
      SELECT b.id FROM public.bets b
      WHERE b.lobby_id IN (SELECT public.get_my_lobby_ids())
    )
  );

CREATE POLICY "entries_insert_own" ON public.bet_entries
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- ─── Transactions Policies ──────────────────────────────────────
CREATE POLICY "transactions_select_own" ON public.transactions
  FOR SELECT USING (auth.uid() = user_id);

-- ============================================================
-- Fertig! Schema ist bereit für Phase 1.
-- ============================================================
