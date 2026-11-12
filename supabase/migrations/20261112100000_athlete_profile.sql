-- Informasi atlet (kontak dan sosial media) dipisah dari m_athlete karena m_athlete dibaca publik oleh Katalog.
-- Tabel ini khusus admin.
CREATE TABLE IF NOT EXISTS public.m_athlete_profile (
  athlete_id uuid PRIMARY KEY REFERENCES public.m_athlete(id) ON DELETE CASCADE,
  application_id uuid REFERENCES public.m_athlete_application(id) ON DELETE SET NULL,
  phone character varying,
  city character varying,
  instagram_username character varying,
  tiktok_username character varying,
  youtube_username character varying,
  training_focus character varying,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL
);

ALTER TABLE public.m_athlete_profile ENABLE ROW LEVEL SECURITY;
CREATE POLICY "admin all" ON public.m_athlete_profile
  FOR ALL TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

-- Isi awal dari pendaftaran dengan nama yang sama: yang approved dulu, lalu yang terbaru.
INSERT INTO public.m_athlete_profile (
  athlete_id, application_id, phone, city, instagram_username, tiktok_username, youtube_username, training_focus
)
SELECT DISTINCT ON (a.id)
  a.id, ap.id, ap.phone, ap.city, ap.instagram_username, ap.tiktok_username, ap.youtube_username, ap.training_focus
FROM public.m_athlete a
JOIN public.m_athlete_application ap ON lower(trim(ap.name)) = lower(trim(a.name))
ORDER BY a.id, (ap.status = 'approved') DESC, ap.created_at DESC
ON CONFLICT (athlete_id) DO NOTHING;
