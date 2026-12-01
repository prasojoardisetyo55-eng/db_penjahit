-- Jalankan SETELAH supabase_antrian_penjahit.sql
-- Membuka akses tabel untuk anon (tanpa login) agar index.html bisa baca/tulis data.
DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['pelanggan','penjahit','layanan','pesanan','pembayaran']
  LOOP
    EXECUTE format('DROP POLICY IF EXISTS "akses_authenticated" ON public.%I', t);
    EXECUTE format('DROP POLICY IF EXISTS "akses_publik" ON public.%I', t);
    EXECUTE format(
      'CREATE POLICY "akses_publik" ON public.%I FOR ALL TO anon, authenticated USING (true) WITH CHECK (true)', t);
  END LOOP;
END $$;

-- Izin level tabel (RLS saja tidak cukup; tanpa GRANT muncul "permission denied for table ...")
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO anon, authenticated;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;
