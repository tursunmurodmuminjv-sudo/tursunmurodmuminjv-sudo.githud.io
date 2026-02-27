-- ═══════════════════════════════════════════════════════════════
--  DASTYOR APP — Supabase Database Setup
--  Ushbu SQL ni Supabase → SQL Editor bo'limiga joylashtiring
--  va "Run" tugmasini bosing
-- ═══════════════════════════════════════════════════════════════

-- ─── 1. USERS jadvalini yaratish ─────────────────────────────
CREATE TABLE IF NOT EXISTS public.users (
  id         uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  name       text NOT NULL DEFAULT 'Foydalanuvchi',
  phone      text UNIQUE NOT NULL,
  pass       text,
  city       text,
  av         text,           -- avatar (base64 yoki URL)
  created_at timestamptz DEFAULT now()
);

-- ─── 2. ADS jadvalini yaratish ───────────────────────────────
CREATE TABLE IF NOT EXISTS public.ads (
  id           uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  title        text NOT NULL,
  description  text,
  price        numeric,
  city         text DEFAULT 'Dushanbe',
  cat          text DEFAULT 'other',   -- home|field|build|help|daily|master|courier|other
  loc_text     text,
  lat          double precision,
  lng          double precision,
  photos       jsonb DEFAULT '[]'::jsonb,  -- base64 rasmlar massivi
  tezkor       boolean DEFAULT false,
  author_name  text DEFAULT 'Foydalanuvchi',
  author_phone text,
  user_id      uuid REFERENCES public.users(id) ON DELETE SET NULL,
  created_at   timestamptz DEFAULT now()
);

-- ─── 3. INDEKSLAR (tezroq qidiruv uchun) ─────────────────────
CREATE INDEX IF NOT EXISTS ads_cat_idx        ON public.ads (cat);
CREATE INDEX IF NOT EXISTS ads_created_idx    ON public.ads (created_at DESC);
CREATE INDEX IF NOT EXISTS ads_user_id_idx    ON public.ads (user_id);
CREATE INDEX IF NOT EXISTS ads_tezkor_idx     ON public.ads (tezkor) WHERE tezkor = true;

-- ─── 4. RLS (Row Level Security) — anon foydalanuvchilar ─────
-- E'lonlarni hamma ko'ra olsin (o'qish uchun)
ALTER TABLE public.ads ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "ads_select_public" ON public.ads;
CREATE POLICY "ads_select_public"
  ON public.ads FOR SELECT
  USING (true);

-- E'lon qo'shish uchun anon ham ruxsat berish
DROP POLICY IF EXISTS "ads_insert_anon" ON public.ads;
CREATE POLICY "ads_insert_anon"
  ON public.ads FOR INSERT
  WITH CHECK (true);

-- Foydalanuvchi o'z e'lonini o'chira olsin (user_id bo'yicha)
DROP POLICY IF EXISTS "ads_delete_own" ON public.ads;
CREATE POLICY "ads_delete_own"
  ON public.ads FOR DELETE
  USING (user_id = (current_setting('request.jwt.claims', true)::json->>'sub')::uuid);

-- ─── Users jadvali uchun RLS ─────────────────────────────────
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "users_select_anon" ON public.users;
CREATE POLICY "users_select_anon"
  ON public.users FOR SELECT
  USING (true);

DROP POLICY IF EXISTS "users_insert_anon" ON public.users;
CREATE POLICY "users_insert_anon"
  ON public.users FOR INSERT
  WITH CHECK (true);

DROP POLICY IF EXISTS "users_update_own" ON public.users;
CREATE POLICY "users_update_own"
  ON public.users FOR UPDATE
  USING (true);

-- ─── 5. TEST MA'LUMOTLARI (ixtiyoriy) ───────────────────────
-- Agar test e'lonlar ko'rmoqchi bo'lsangiz quyidagi izohni oching:
/*
INSERT INTO public.ads (title, description, price, city, cat, author_name, tezkor)
VALUES
  ('Yer chopish', 'Bog va dala ishlari uchun tajribali ishchi', 100, 'Dushanbe',  'field', 'Tursunmurod', false),
  ('Kvartira tozalash', 'Generalnaya uborka va kundalik tozalash', 80, 'Dushanbe', 'home', 'Sarvinoz', true),
  ('Usta — santexnika', 'Santexnik va quvur ishlari', 150, 'Khujand', 'master', 'Bahodir usta', false),
  ('Kuryer xizmati', 'Shahar ichida tez yetkazib berish', 50, 'Dushanbe', 'courier', 'Jahongir', false);
*/

-- ─── Muvaffaqiyatli tugadi ✓ ─────────────────────────────────
-- Keyin Supabase → Settings → API bo'limidan:
--   • Project URL  → SUPABASE_URL ga joylashtiring
--   • anon public  → SUPABASE_ANON_KEY ga joylashtiring
