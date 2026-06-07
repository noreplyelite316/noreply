-- Supabase migration: Create public storage bucket and allow anonymous/authenticated operations
-- Bucket: produtos
-- Policies: allow INSERT/SELECT/UPDATE/DELETE on storage.objects for anon and authenticated users

DO $$
BEGIN
  PERFORM storage.create_bucket('produtos', true);
EXCEPTION WHEN OTHERS THEN
  IF SQLERRM ILIKE '%already exists%' THEN
    PERFORM storage.update_bucket('produtos', true);
  ELSE
    RAISE;
  END IF;
END $$;

-- Ensure bucket is public
SELECT storage.update_bucket('produtos', true);

-- Allow all storage object operations for anonymous and authenticated users on bucket produtos
CREATE POLICY IF NOT EXISTS "Permitir todas operacoes em produtos anon e auth"
  ON storage.objects
  AS permissive
  FOR ALL
  TO anon, authenticated
  USING (bucket_id = 'produtos'::text)
  WITH CHECK (bucket_id = 'produtos'::text);

-- Explicitly allow public select from bucket produtos, if storage.objects policies require it
CREATE POLICY IF NOT EXISTS "Permitir selecao publica de objetos produtos"
  ON storage.objects
  AS permissive
  FOR SELECT
  TO anon, authenticated
  USING (bucket_id = 'produtos'::text);
