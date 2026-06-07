-- Supabase storage migration: create public bucket 'produtos' and allow public read/write access
-- This uses direct SQL commands without anonymous PL/pgSQL blocks.

INSERT INTO storage.buckets (name, public)
VALUES ('produtos', true)
ON CONFLICT (name) DO UPDATE
SET public = true;

ALTER TABLE IF EXISTS storage.objects ENABLE ROW LEVEL SECURITY;

CREATE POLICY IF NOT EXISTS "Allow all storage operations for produtos bucket"
  ON storage.objects
  AS permissive
  FOR ALL
  TO anon, authenticated
  USING (bucket_id = 'produtos'::text)
  WITH CHECK (bucket_id = 'produtos'::text);

CREATE POLICY IF NOT EXISTS "Allow public select for produtos bucket"
  ON storage.objects
  AS permissive
  FOR SELECT
  TO anon, authenticated
  USING (bucket_id = 'produtos'::text);
