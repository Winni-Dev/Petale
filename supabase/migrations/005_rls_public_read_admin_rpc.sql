-- RLS Security Hardening + Admin RPC (No Supabase Auth Required)
-- Goal:
-- - Public can SELECT public-facing product data
-- - Public CANNOT INSERT/UPDATE/DELETE
-- - Admin can write/update via SECURITY DEFINER RPC functions

BEGIN;

-- Needed by crypt()/bcrypt in your `is_admin()` and `setup_admin()`
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Ensure RLS is enabled for all tables
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sub_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_images ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.promo_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.promo_codes ENABLE ROW LEVEL SECURITY;

-- =========================
-- Public read policies
-- =========================

-- Fix product_images to be public-only for images of active products
DROP POLICY IF EXISTS "Public can view product_images" ON public.product_images;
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

-- Promo tables:
-- - public can read (no public write)
DROP POLICY IF EXISTS "Allow public read promo_settings" ON public.promo_settings;
DROP POLICY IF EXISTS "Allow public read promo_codes" ON public.promo_codes;
DROP POLICY IF EXISTS "Allow all on promo_settings" ON public.promo_settings;
DROP POLICY IF EXISTS "Allow all on promo_codes" ON public.promo_codes;

CREATE POLICY "Public can view promo_settings"
ON public.promo_settings
FOR SELECT
USING (true);

CREATE POLICY "Public can view active promo_codes"
ON public.promo_codes
FOR SELECT
USING (is_active = true);

-- =========================
-- Admin RPC helper
-- =========================

-- This helper validates email/password against `admin_config`.
-- It does NOT return data to avoid creating a credential oracle.
CREATE OR REPLACE FUNCTION public.admin_assert_is_admin(
  p_email TEXT,
  p_password TEXT
) RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NOT public.is_admin(p_email, p_password) THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;
END;
$$;

-- =========================
-- Admin RPC: products CRUD
-- =========================

CREATE OR REPLACE FUNCTION public.admin_list_products(
  p_email TEXT,
  p_password TEXT
)
RETURNS TABLE(
  id UUID,
  name TEXT,
  description TEXT,
  price INTEGER,
  image_url TEXT,
  category_id UUID,
  category_name TEXT,
  sub_category_id UUID,
  sub_category_name TEXT,
  is_active BOOLEAN,
  images JSONB,
  created_at TIMESTAMPTZ
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM public.admin_assert_is_admin(p_email, p_password);

  RETURN QUERY
  SELECT
    p.id,
    p.name,
    p.description,
    p.price,
    p.image_url,
    p.category_id,
    c.name AS category_name,
    p.sub_category_id,
    sc.name AS sub_category_name,
    p.is_active,
    COALESCE((
      SELECT jsonb_agg(pi.image_url ORDER BY pi.created_at)
      FROM public.product_images pi
      WHERE pi.product_id = p.id
    ), '[]'::jsonb) AS images,
    p.created_at
  FROM public.products p
  JOIN public.categories c
    ON c.id = p.category_id
  JOIN public.sub_categories sc
    ON sc.id = p.sub_category_id
  ORDER BY p.created_at DESC;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_upsert_product(
  p_email TEXT,
  p_password TEXT,
  p_product_id UUID,
  p_name TEXT,
  p_description TEXT,
  p_price INTEGER,
  p_image_url TEXT,
  p_category_id UUID,
  p_sub_category_id UUID,
  p_is_active BOOLEAN DEFAULT true
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_id UUID;
BEGIN
  PERFORM public.admin_assert_is_admin(p_email, p_password);

  IF p_product_id IS NULL THEN
    INSERT INTO public.products(
      name,
      description,
      price,
      image_url,
      category_id,
      sub_category_id,
      is_active
    ) VALUES (
      p_name,
      p_description,
      p_price,
      p_image_url,
      p_category_id,
      p_sub_category_id,
      COALESCE(p_is_active, true)
    )
    RETURNING id INTO v_id;
  ELSE
    UPDATE public.products
    SET
      name = p_name,
      description = p_description,
      price = p_price,
      image_url = p_image_url,
      category_id = p_category_id,
      sub_category_id = p_sub_category_id,
      is_active = COALESCE(p_is_active, true)
    WHERE id = p_product_id
    RETURNING id INTO v_id;

    IF v_id IS NULL THEN
      RAISE EXCEPTION 'Product not found: %', p_product_id;
    END IF;
  END IF;

  RETURN v_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_set_product_images(
  p_email TEXT,
  p_password TEXT,
  p_product_id UUID,
  p_images JSONB
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  img TEXT;
BEGIN
  PERFORM public.admin_assert_is_admin(p_email, p_password);

  -- Normalize null to empty array
  IF p_images IS NULL THEN
    p_images := '[]'::jsonb;
  END IF;

  DELETE FROM public.product_images
  WHERE product_id = p_product_id;

  -- p_images must be a JSON array of strings
  FOR img IN
    SELECT jsonb_array_elements_text(p_images)
  LOOP
    INSERT INTO public.product_images(product_id, image_url)
    VALUES (p_product_id, img);
  END LOOP;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_delete_product(
  p_email TEXT,
  p_password TEXT,
  p_product_id UUID
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM public.admin_assert_is_admin(p_email, p_password);
  DELETE FROM public.products
  WHERE id = p_product_id;
END;
$$;

-- =========================
-- Admin RPC: categories CRUD
-- =========================

CREATE OR REPLACE FUNCTION public.admin_list_categories(
  p_email TEXT,
  p_password TEXT
)
RETURNS TABLE(
  id UUID,
  name TEXT,
  slug TEXT,
  created_at TIMESTAMPTZ
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM public.admin_assert_is_admin(p_email, p_password);
  RETURN QUERY
  SELECT id, name, slug, created_at
  FROM public.categories
  ORDER BY created_at DESC;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_upsert_category(
  p_email TEXT,
  p_password TEXT,
  p_category_id UUID,
  p_name TEXT,
  p_slug TEXT
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_id UUID;
BEGIN
  PERFORM public.admin_assert_is_admin(p_email, p_password);

  IF p_category_id IS NULL THEN
    INSERT INTO public.categories(name, slug)
    VALUES (p_name, p_slug)
    RETURNING id INTO v_id;
  ELSE
    UPDATE public.categories
    SET name = p_name,
        slug = p_slug
    WHERE id = p_category_id
    RETURNING id INTO v_id;

    IF v_id IS NULL THEN
      RAISE EXCEPTION 'Category not found: %', p_category_id;
    END IF;
  END IF;

  RETURN v_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_delete_category(
  p_email TEXT,
  p_password TEXT,
  p_category_id UUID
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM public.admin_assert_is_admin(p_email, p_password);
  DELETE FROM public.categories
  WHERE id = p_category_id;
END;
$$;

-- =========================
-- Admin RPC: sub-categories CRUD
-- =========================

CREATE OR REPLACE FUNCTION public.admin_list_sub_categories(
  p_email TEXT,
  p_password TEXT
)
RETURNS TABLE(
  id UUID,
  category_id UUID,
  category_name TEXT,
  name TEXT,
  slug TEXT,
  created_at TIMESTAMPTZ
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM public.admin_assert_is_admin(p_email, p_password);
  RETURN QUERY
  SELECT
    sc.id,
    sc.category_id,
    c.name AS category_name,
    sc.name,
    sc.slug,
    sc.created_at
  FROM public.sub_categories sc
  JOIN public.categories c
    ON c.id = sc.category_id
  ORDER BY sc.created_at DESC;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_upsert_sub_category(
  p_email TEXT,
  p_password TEXT,
  p_sub_category_id UUID,
  p_category_id UUID,
  p_name TEXT,
  p_slug TEXT
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_id UUID;
BEGIN
  PERFORM public.admin_assert_is_admin(p_email, p_password);

  IF p_sub_category_id IS NULL THEN
    INSERT INTO public.sub_categories(category_id, name, slug)
    VALUES (p_category_id, p_name, p_slug)
    RETURNING id INTO v_id;
  ELSE
    UPDATE public.sub_categories
    SET category_id = p_category_id,
        name = p_name,
        slug = p_slug
    WHERE id = p_sub_category_id
    RETURNING id INTO v_id;

    IF v_id IS NULL THEN
      RAISE EXCEPTION 'Sub-category not found: %', p_sub_category_id;
    END IF;
  END IF;

  RETURN v_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_delete_sub_category(
  p_email TEXT,
  p_password TEXT,
  p_sub_category_id UUID
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM public.admin_assert_is_admin(p_email, p_password);
  DELETE FROM public.sub_categories
  WHERE id = p_sub_category_id;
END;
$$;

-- =========================
-- Admin RPC: settings update
-- =========================

CREATE OR REPLACE FUNCTION public.admin_get_settings(
  p_email TEXT,
  p_password TEXT
)
RETURNS TABLE(
  id UUID,
  shop_name TEXT,
  whatsapp_number TEXT,
  currency TEXT,
  admin_email TEXT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM public.admin_assert_is_admin(p_email, p_password);

  RETURN QUERY
  SELECT id, shop_name, whatsapp_number, currency, admin_email
  FROM public.settings
  ORDER BY created_at DESC
  LIMIT 1;
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_update_settings(
  p_email TEXT,
  p_password TEXT,
  p_shop_name TEXT,
  p_whatsapp_number TEXT,
  p_currency TEXT,
  p_admin_email TEXT
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM public.admin_assert_is_admin(p_email, p_password);

  UPDATE public.settings
  SET shop_name = p_shop_name,
      whatsapp_number = p_whatsapp_number,
      currency = p_currency,
      admin_email = p_admin_email
  WHERE id = (
    SELECT id
    FROM public.settings
    ORDER BY created_at DESC
    LIMIT 1
  );
END;
$$;

COMMIT;

