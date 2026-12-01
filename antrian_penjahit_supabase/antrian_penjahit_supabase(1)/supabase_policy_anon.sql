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
