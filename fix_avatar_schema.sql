-- ============================================================
-- BetCircle – Avatar Upload Setup
-- Ausführen in: Supabase Dashboard → SQL Editor
-- ============================================================

-- SCHRITT 1: avatar_url Spalte zur users-Tabelle hinzufügen
ALTER TABLE public.users
  ADD COLUMN IF NOT EXISTS avatar_url TEXT;

-- SCHRITT 2: Storage Bucket erstellen (public = Bilder ohne Auth lesbar)
INSERT INTO storage.buckets (id, name, public)
VALUES ('avatars', 'avatars', true)
ON CONFLICT (id) DO NOTHING;

-- SCHRITT 3: Storage RLS Policies

-- Jeder kann Avatare lesen (public bucket)
CREATE POLICY "Avatare öffentlich lesbar"
ON storage.objects FOR SELECT
USING (bucket_id = 'avatars');

-- Eingeloggter User kann in seinen eigenen Ordner hochladen
CREATE POLICY "User kann eigenen Avatar hochladen"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'avatars'
  AND auth.uid()::text = (storage.foldername(name))[1]
);

-- User kann sein eigenes Bild ersetzen (upsert)
CREATE POLICY "User kann eigenen Avatar ersetzen"
ON storage.objects FOR UPDATE
USING (
  bucket_id = 'avatars'
  AND auth.uid()::text = (storage.foldername(name))[1]
);

-- User kann sein Bild löschen
CREATE POLICY "User kann eigenen Avatar löschen"
ON storage.objects FOR DELETE
USING (
  bucket_id = 'avatars'
  AND auth.uid()::text = (storage.foldername(name))[1]
);
