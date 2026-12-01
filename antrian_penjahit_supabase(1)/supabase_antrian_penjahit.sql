-- =====================================================
-- DB Antrian Penjahit - versi Supabase (PostgreSQL)
-- Jalankan di: Supabase Dashboard > SQL Editor
-- (Tidak perlu CREATE DATABASE / USE, Supabase sudah menyediakan database)
-- =====================================================

-- (Opsional) hapus tabel lama kalau mau mulai dari nol
-- DROP TABLE IF EXISTS pembayaran, pesanan, layanan, penjahit, pelanggan CASCADE;

-- 1. Tabel Pelanggan
CREATE TABLE public.pelanggan (
  id_pelanggan   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nama           VARCHAR(100) NOT NULL,
  no_hp          VARCHAR(15)  NOT NULL,
  alamat         VARCHAR(200),
  catatan_ukuran TEXT
);

-- 2. Tabel Penjahit
CREATE TABLE public.penjahit (
  id_penjahit    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nama_penjahit  VARCHAR(100) NOT NULL,
  no_hp          VARCHAR(15),
  username       VARCHAR(30)  NOT NULL UNIQUE
);

-- 3. Tabel Layanan
CREATE TABLE public.layanan (
  id_layanan     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nama_layanan   VARCHAR(100) NOT NULL,
  kategori       VARCHAR(50)  NOT NULL,
  estimasi_hari  INT          NOT NULL,
  harga_dasar    NUMERIC(10,0) NOT NULL
);

-- 4. Tabel Pesanan
CREATE TABLE public.pesanan (
  id_pesanan       INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_pelanggan     INT NOT NULL REFERENCES public.pelanggan(id_pelanggan),
  id_penjahit      INT NOT NULL REFERENCES public.penjahit(id_penjahit),
  id_layanan       INT NOT NULL REFERENCES public.layanan(id_layanan),
  tgl_pesan        DATE NOT NULL,
  tgl_deadline     DATE NOT NULL,
  jumlah           INT NOT NULL DEFAULT 1,
  keterangan_model TEXT,
  status_antrean   VARCHAR(30) NOT NULL DEFAULT 'Menunggu Antrean',
  total_biaya      NUMERIC(12,0) NOT NULL DEFAULT 0
);

-- 5. Tabel Pembayaran
CREATE TABLE public.pembayaran (
  id_bayar     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_pesanan   INT NOT NULL REFERENCES public.pesanan(id_pesanan),
  tgl_bayar    DATE NOT NULL,
  jumlah_bayar NUMERIC(12,0) NOT NULL,
  metode       VARCHAR(20)  NOT NULL
);

-- Index untuk foreign key (Postgres tidak membuatnya otomatis)
CREATE INDEX idx_pesanan_pelanggan ON public.pesanan(id_pelanggan);
CREATE INDEX idx_pesanan_penjahit  ON public.pesanan(id_penjahit);
CREATE INDEX idx_pesanan_layanan   ON public.pesanan(id_layanan);
CREATE INDEX idx_pembayaran_pesanan ON public.pembayaran(id_pesanan);


-- =====================================================
-- INPUT DATA (DML)
-- =====================================================

INSERT INTO public.pelanggan (nama, no_hp, alamat, catatan_ukuran) VALUES
('Yanto kopling',  '081234567801', 'Godean, Sleman',         'LD: 100cm, PL: 60cm, LP: 82cm, PB: 72cm'),
('Lastri Bakmi',   '081234567802', 'Gamping, Sleman',        'LD: 105cm, PL: 62cm, LP: 88cm, PB: 75cm'),
('Joko Mabel',     '081234567803', 'Gondokusuman, Sleman',   'LD: 96cm, PL: 58cm, LP: 78cm, PB: 70cm'),
('Arufin AC',      '081234567804', 'Imogiri, Bantul',        'LD: 110cm, PL: 63cm, LP: 92cm, PB: 76cm'),
('Supriadi Sopir', '081234567805', 'Wates, Kulonprogo',      'LD: 98cm, PL: 59cm, LP: 80cm, PB: 71cm'),
('Slamet Sayur',   '081234567806', 'Wonosari, Gunungkidul',  'LD: 102cm, PL: 61cm, LP: 85cm, PB: 73cm');

INSERT INTO public.penjahit (nama_penjahit, no_hp, username) VALUES
('Agus Tailor',   '082111000001', 'agus_jahit'),
('Dina Modiste',  '082111000002', 'dina_modiste'),
('Doni Permana',  '082111000003', 'doni_tailor'),
('Lihai Jaya',    '082111000004', 'jaya_potong'),
('Fajar Sadboy',  '082111000005', 'fajar_finishing');

INSERT INTO public.layanan (nama_layanan, kategori, estimasi_hari, harga_dasar) VALUES
('Jahit Kemeja Batik',        'Baju Pria',   5,  150000),
('Jahit Jas Formal',          'Baju Pria',   10, 500000),
('Jahit Celana Bahan',        'Celana Pria', 4,  120000),
('Jahit Gaun Pesta / Kebaya', 'Baju Wanita', 8,  350000),
('Permak / Potong Celana',    'Permak',      2,  30000);

-- id_pesanan tidak diisi manual, otomatis 1..6 karena tabel masih kosong
INSERT INTO public.pesanan (id_pelanggan, id_penjahit, id_layanan, tgl_pesan, tgl_deadline, jumlah, keterangan_model, status_antrean, total_biaya) VALUES
(1, 1, 1, '2026-10-01', '2026-10-06', 2, 'Kemeja batik furing dalam, saku sembunyi', 'Selesai',           300000),
(2, 2, 4, '2026-10-03', '2026-10-11', 1, 'Kebaya modern payet bagian dada',          'Selesai',           350000),
(3, 1, 2, '2026-10-05', '2026-10-15', 1, 'Jas pengantin 2 kancing, slimfit',         'Sedang Dikerjakan', 500000),
(4, 3, 3, '2026-10-08', '2026-10-12', 2, 'Celana bahan hitam standar kerja',         'Menunggu Antrean',  240000),
(5, 4, 5, '2026-10-09', '2026-10-11', 3, 'Potong panjang celana jeans',              'Siap Diambil',      90000),
(6, 2, 1, '2026-10-10', '2026-10-15', 1, 'Kemeja lengan pendek polos',               'Menunggu Antrean',  150000);

INSERT INTO public.pembayaran (id_pesanan, tgl_bayar, jumlah_bayar, metode) VALUES
(1, '2026-10-01', 300000, 'Cash'),
(2, '2026-10-03', 200000, 'Transfer BCA'),
(2, '2026-10-11', 150000, 'Cash'),
(3, '2026-10-05', 250000, 'Transfer QRIS'),
(4, '2026-10-08', 100000, 'Cash'),
(5, '2026-10-09',  90000, 'Transfer DANA');


-- =====================================================
-- ROW LEVEL SECURITY (khusus Supabase)
-- Supabase menyarankan RLS aktif di semua tabel di schema public.
-- Policy di bawah: hanya user yang sudah login (authenticated) yang boleh akses.
-- Sesuaikan dengan kebutuhan aplikasimu.
-- =====================================================

ALTER TABLE public.pelanggan  ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.penjahit   ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.layanan    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pesanan    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pembayaran ENABLE ROW LEVEL SECURITY;

CREATE POLICY "akses_authenticated" ON public.pelanggan
  FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "akses_authenticated" ON public.penjahit
  FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "akses_authenticated" ON public.layanan
  FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "akses_authenticated" ON public.pesanan
  FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "akses_authenticated" ON public.pembayaran
  FOR ALL TO authenticated USING (true) WITH CHECK (true);


-- =====================================================
-- UJI INSERT / UPDATE / DELETE
-- =====================================================

-- INSERT data uji
INSERT INTO public.pelanggan (nama, no_hp, alamat, catatan_ukuran)
VALUES ('Data Uji Pelanggan', '081234567899', 'Sleman', 'LD: 90cm, LP: 75cm');
SELECT * FROM public.pelanggan;

-- UPDATE nomor HP pelanggan 3
UPDATE public.pelanggan
SET no_hp = '081234567900'
WHERE id_pelanggan = 3;
SELECT * FROM public.pelanggan;

-- UPDATE status antrean pesanan 3
UPDATE public.pesanan
SET status_antrean = 'Siap Diambil'
WHERE id_pesanan = 3;
SELECT * FROM public.pesanan;

-- DELETE data uji
DELETE FROM public.pelanggan
WHERE nama = 'Data Uji Pelanggan';
SELECT * FROM public.pelanggan;

-- Uji kedua
INSERT INTO public.pelanggan (nama, no_hp, alamat, catatan_ukuran)
VALUES ('Data Uji Hapus', '081299998888', 'Wonosari', 'LD: 95cm, LP: 80cm');

UPDATE public.pelanggan
SET no_hp = '081234567999', alamat = 'Piyaman, Wonosari'
WHERE id_pelanggan = 4;

DELETE FROM public.pelanggan
WHERE nama = 'Data Uji Hapus';
SELECT * FROM public.pelanggan;


-- =====================================================
-- QUERY LAPORAN
-- =====================================================

-- Pesanan yang belum selesai, urut deadline
SELECT p.id_pesanan, pl.nama AS pelanggan, l.nama_layanan, p.tgl_deadline, p.status_antrean
FROM public.pesanan p
JOIN public.pelanggan pl ON p.id_pelanggan = pl.id_pelanggan
JOIN public.layanan l    ON p.id_layanan   = l.id_layanan
WHERE p.status_antrean <> 'Selesai'
ORDER BY p.tgl_deadline ASC;

-- Semua pesanan lengkap dengan penjahit
SELECT p.id_pesanan, pl.nama AS pelanggan, pt.nama_penjahit AS penjahit,
       l.nama_layanan, p.tgl_pesan, p.tgl_deadline, p.status_antrean, p.total_biaya
FROM public.pesanan p
JOIN public.pelanggan pl ON p.id_pelanggan = pl.id_pelanggan
JOIN public.penjahit pt  ON p.id_penjahit  = pt.id_penjahit
JOIN public.layanan l    ON p.id_layanan   = l.id_layanan
ORDER BY p.tgl_pesan;

-- Total unit per layanan
SELECT l.nama_layanan, SUM(p.jumlah) AS total_unit_dipesan
FROM public.pesanan p
JOIN public.layanan l ON p.id_layanan = l.id_layanan
GROUP BY l.id_layanan, l.nama_layanan
ORDER BY total_unit_dipesan DESC;

-- Pendapatan per bulan (DATE_FORMAT MySQL -> to_char Postgres)
SELECT to_char(tgl_bayar, 'YYYY-MM') AS bulan, SUM(jumlah_bayar) AS total_pendapatan
FROM public.pembayaran
GROUP BY to_char(tgl_bayar, 'YYYY-MM')
ORDER BY bulan;

-- Sisa tagihan per pesanan
SELECT p.id_pesanan, p.total_biaya,
       COALESCE(SUM(b.jumlah_bayar), 0) AS sudah_dibayar,
       (p.total_biaya - COALESCE(SUM(b.jumlah_bayar), 0)) AS sisa_tagihan
FROM public.pesanan p
LEFT JOIN public.pembayaran b ON b.id_pesanan = p.id_pesanan
GROUP BY p.id_pesanan, p.total_biaya
ORDER BY p.id_pesanan;
