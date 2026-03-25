-- RLS Policies using Supabase Auth JWT (admin identified by JWT email)
-- Public: read-only product browsing (+ promo read)
-- No public writes
-- Admin: read/write via JWT email mapped to public.admin_config (is_active=true)
--
-- NOTE on `orders`:
-- Your public frontend currently creates orders via `supabase.from('orders').insert(...)`.
-- If you want ZERO public writes (strict requirement), remove the "Public can insert orders" policy.

BEGIN;

-- Enable RLS
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sub_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_images ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.promo_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.promo_codes ENABLE ROW LEVEL SECURITY;

-- Ensure the admin email is present in admin_config
-- (Used by RLS policies to allow admin actions.)
INSERT INTO public.admin_config (admin_email, password_hash, is_active)
VALUES ('admin@petal.com', '__unused__', true)
ON CONFLICT (admin_email)
DO UPDATE SET is_active = true;

-- Admin config: allow only admin to SELECT it (needed for EXISTS() inside other policies)
DROP POLICY IF EXISTS "No direct access to admin_config" ON public.admin_config;
DROP POLICY IF EXISTS "Admin can view admin_config" ON public.admin_config;

CREATE POLICY "Admin can view admin_config"
ON public.admin_config
FOR SELECT
USING (
  is_active = true
  AND admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
);

-- Helper expression repeated in each policy:
-- EXISTS (SELECT 1 FROM public.admin_config ac WHERE ac.is_active=true AND ac.admin_email = jwt_email)

-- =========================
-- categories
-- =========================
DROP POLICY IF EXISTS "Public can view categories" ON public.categories;
DROP POLICY IF EXISTS "Admin full access to categories" ON public.categories;

CREATE POLICY "Public can view categories"
ON public.categories
FOR SELECT
USING (true);

CREATE POLICY "Admin full access to categories"
ON public.categories
FOR ALL
USING (
  EXISTS (
    SELECT 1
    FROM public.admin_config ac
    WHERE ac.is_active = true
      AND ac.admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.admin_config ac
    WHERE ac.is_active = true
      AND ac.admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
  )
);

-- =========================
-- sub_categories
-- =========================
DROP POLICY IF EXISTS "Public can view sub_categories" ON public.sub_categories;
DROP POLICY IF EXISTS "Admin full access to sub_categories" ON public.sub_categories;

CREATE POLICY "Public can view sub_categories"
ON public.sub_categories
FOR SELECT
USING (true);

CREATE POLICY "Admin full access to sub_categories"
ON public.sub_categories
FOR ALL
USING (
  EXISTS (
    SELECT 1
    FROM public.admin_config ac
    WHERE ac.is_active = true
      AND ac.admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.admin_config ac
    WHERE ac.is_active = true
      AND ac.admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
  )
);

-- =========================
-- products
-- =========================
DROP POLICY IF EXISTS "Public can view products" ON public.products;
DROP POLICY IF EXISTS "Admin full access to products" ON public.products;

CREATE POLICY "Public can view products (active only)"
ON public.products
FOR SELECT
USING (is_active = true);

CREATE POLICY "Admin full access to products"
ON public.products
FOR ALL
USING (
  EXISTS (
    SELECT 1
    FROM public.admin_config ac
    WHERE ac.is_active = true
      AND ac.admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.admin_config ac
    WHERE ac.is_active = true
      AND ac.admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
  )
);

-- =========================
-- product_images
-- =========================
DROP POLICY IF EXISTS "Public can view product_images" ON public.product_images;
DROP POLICY IF EXISTS "Admin full access to product_images" ON public.product_images;

CREATE POLICY "Public can view product_images (active products only)"
ON public.product_images
FOR SELECT
USING (
  EXISTS (
    SELECT 1
    FROM public.products p
    WHERE p.id = public.product_images.product_id
      AND p.is_active = true
  )
);

CREATE POLICY "Admin full access to product_images"
ON public.product_images
FOR ALL
USING (
  EXISTS (
    SELECT 1
    FROM public.admin_config ac
    WHERE ac.is_active = true
      AND ac.admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.admin_config ac
    WHERE ac.is_active = true
      AND ac.admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
  )
);

-- =========================
-- settings (admin only)
-- =========================
DROP POLICY IF EXISTS "Public can view shop settings" ON public.settings;
DROP POLICY IF EXISTS "Admin full access to settings" ON public.settings;

CREATE POLICY "Admin full access to settings"
ON public.settings
FOR ALL
USING (
  EXISTS (
    SELECT 1
    FROM public.admin_config ac
    WHERE ac.is_active = true
      AND ac.admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.admin_config ac
    WHERE ac.is_active = true
      AND ac.admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
  )
);

-- =========================
-- promo_settings + promo_codes
-- =========================
DROP POLICY IF EXISTS "Allow public read promo_settings" ON public.promo_settings;
DROP POLICY IF EXISTS "Allow all on promo_settings" ON public.promo_settings;

CREATE POLICY "Public can view promo_settings"
ON public.promo_settings
FOR SELECT
USING (true);

CREATE POLICY "Admin full access to promo_settings"
ON public.promo_settings
FOR ALL
USING (
  EXISTS (
    SELECT 1
    FROM public.admin_config ac
    WHERE ac.is_active = true
      AND ac.admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.admin_config ac
    WHERE ac.is_active = true
      AND ac.admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
  )
);

DROP POLICY IF EXISTS "Allow public read promo_codes" ON public.promo_codes;
DROP POLICY IF EXISTS "Allow all on promo_codes" ON public.promo_codes;

CREATE POLICY "Public can view active promo_codes"
ON public.promo_codes
FOR SELECT
USING (is_active = true);

CREATE POLICY "Admin full access to promo_codes"
ON public.promo_codes
FOR ALL
USING (
  EXISTS (
    SELECT 1
    FROM public.admin_config ac
    WHERE ac.is_active = true
      AND ac.admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.admin_config ac
    WHERE ac.is_active = true
      AND ac.admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
  )
);

-- =========================
-- orders
-- =========================
-- Admin can read/manage orders
DROP POLICY IF EXISTS "Admin full access to orders" ON public.orders;

CREATE POLICY "Admin full access to orders"
ON public.orders
FOR ALL
USING (
  EXISTS (
    SELECT 1
    FROM public.admin_config ac
    WHERE ac.is_active = true
      AND ac.admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.admin_config ac
    WHERE ac.is_active = true
      AND ac.admin_email = (current_setting('request.jwt.claims', true)::json->>'email')
  )
);

-- Public can INSERT orders (needed for your WhatsApp order flow).
-- If you truly want ZERO public writes, DROP this policy.
DROP POLICY IF EXISTS "Public can insert orders" ON public.orders;
CREATE POLICY "Public can insert orders"
ON public.orders
FOR INSERT
WITH CHECK (true);

COMMIT;

