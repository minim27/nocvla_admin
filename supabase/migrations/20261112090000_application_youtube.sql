-- Form Join Nocvla Athlete di Katalog mengisi TikTok dan YouTube (opsional).
ALTER TABLE public.m_athlete_application
  ADD COLUMN IF NOT EXISTS youtube_username character varying;
