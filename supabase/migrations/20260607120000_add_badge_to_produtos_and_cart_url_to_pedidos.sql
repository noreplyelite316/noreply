-- Add badge field to produtos and cart_url to pedidos

ALTER TABLE public.produtos
  ADD COLUMN IF NOT EXISTS badge TEXT;

ALTER TABLE public.pedidos
  ADD COLUMN IF NOT EXISTS cart_url TEXT;

-- Backfill product badges for 316 material
UPDATE public.produtos
SET badge = 'AÇO LEGÍTIMO 316L'
WHERE badge IS NULL AND material ILIKE '%316%';
