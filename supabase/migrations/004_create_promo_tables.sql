-- Migration: Promo code system
-- Tables: promo_settings, promo_codes

-- Table promo_settings (1 ligne = config globale)
CREATE TABLE IF NOT EXISTS public.promo_settings (
  id bigint PRIMARY KEY,
  promo_enabled boolean DEFAULT false
);

-- Table promo_codes
CREATE TABLE IF NOT EXISTS public.promo_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text UNIQUE NOT NULL,
  discount_percent int NOT NULL,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

-- Insertion ligne par défaut
INSERT INTO public.promo_settings (id, promo_enabled)
VALUES (1, false)
ON CONFLICT (id) DO NOTHING;

-- RLS : lecture publique pour le client, modification admin (à ajuster selon vos policies)
ALTER TABLE public.promo_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.promo_codes ENABLE ROW LEVEL SECURITY;

-- Politique lecture publique (pour vérifier les codes côté client)
CREATE POLICY "Allow public read promo_settings" ON public.promo_settings FOR SELECT USING (true);
CREATE POLICY "Allow public read promo_codes" ON public.promo_codes FOR SELECT USING (true);

-- Politique admin (lecture + update pour promo_settings, CRUD pour promo_codes)
-- Adaptez ces policies selon votre auth admin
CREATE POLICY "Allow all on promo_settings" ON public.promo_settings FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all on promo_codes" ON public.promo_codes FOR ALL USING (true) WITH CHECK (true);
