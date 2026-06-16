-- ============================================================
-- BetCircle – Fix: Infinite Recursion in RLS Policies
-- Ausführen in: Supabase Dashboard → SQL Editor
-- ============================================================

-- SCHRITT 1: Helper-Funktion anlegen (bypassed RLS via SECURITY DEFINER)
CREATE OR REPLACE FUNCTION public.get_my_lobby_ids()
RETURNS SETOF UUID
LANGUAGE SQL SECURITY DEFINER STABLE
AS $$
  SELECT lobby_id FROM public.lobby_members WHERE user_id = auth.uid();
$$;

-- SCHRITT 2: Rekursive Policies droppen & neu anlegen

-- lobby_members: war selbstreferenzierend → fix
DROP POLICY IF EXISTS "members_select_own_lobbies" ON public.lobby_members;
CREATE POLICY "members_select_own_lobbies" ON public.lobby_members
  FOR SELECT USING (
    lobby_id IN (SELECT public.get_my_lobby_ids())
  );

-- lobbies: referenzierte lobby_members → kann Rekursion auslösen
DROP POLICY IF EXISTS "lobbies_select_members" ON public.lobbies;
CREATE POLICY "lobbies_select_members" ON public.lobbies
  FOR SELECT USING (
    id IN (SELECT public.get_my_lobby_ids())
    OR owner_id = auth.uid()
  );

-- bets: selbes Problem
DROP POLICY IF EXISTS "bets_select_members" ON public.bets;
CREATE POLICY "bets_select_members" ON public.bets
  FOR SELECT USING (
    lobby_id IN (SELECT public.get_my_lobby_ids())
  );

DROP POLICY IF EXISTS "bets_insert_members" ON public.bets;
CREATE POLICY "bets_insert_members" ON public.bets
  FOR INSERT WITH CHECK (
    lobby_id IN (SELECT public.get_my_lobby_ids())
  );

-- bet_entries: selbes Problem
DROP POLICY IF EXISTS "entries_select_members" ON public.bet_entries;
CREATE POLICY "entries_select_members" ON public.bet_entries
  FOR SELECT USING (
    bet_id IN (
      SELECT b.id FROM public.bets b
      WHERE b.lobby_id IN (SELECT public.get_my_lobby_ids())
    )
  );
