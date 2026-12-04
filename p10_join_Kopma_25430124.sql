-- =================================================================
-- Berkas       : p10_join_kopma_25430124.sql
-- Nama         : Daffa Bima Perdana
-- NIM          : 25430124
-- Deskripsi    : Skrip Kueri JOIN Modul 10 Proyek 
-- =================================================================

USE perpus_124;

-- Aktifkan mode ketat pengelompokan sesuai syarat modul
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- -----------------------------------------------------------------
-- D.1 INNER JOIN: Buku yang sering dipinjam Bulan Oktober (KI-02)
-- -----------------------------------------------------------------
SELECT b.id_buku, b.judul_buku, COUNT(pm.id_peminjaman) AS total_dipinjam
FROM peminjaman pm
JOIN buku b ON b.id_buku = pm.id_buku
WHERE pm.tanggal_pinjam >= '2026-10-01' AND pm.tanggal_pinjam < '2026-11-01'
GROUP BY b.id_buku, b.judul_buku
ORDER BY total_dipinjam DESC
LIMIT 5;

-- -----------------------------------------------------------------
-- D.2 JOIN Tiga Tabel: hasil untuk merekapitulasi jumlah transaksi peminjaman dan total denda masing-masing anggota (KI-04)
-- -----------------------------------------------------------------
SELECT a.id_anggota, a.nama_anggota,
       COUNT(pm.id_peminjaman) AS total_pinjam,
       COALESCE(SUM(pm.denda), 0) AS total_denda
FROM anggota a
JOIN peminjaman pm ON pm.id_anggota = a.id_anggota
JOIN buku b ON b.id_buku = pm.id_buku
GROUP BY a.id_anggota, a.nama_anggota
ORDER BY total_denda DESC, total_pinjam DESC
LIMIT 5;

-- -----------------------------------------------------------------
-- D.3 LEFT JOIN: Mencari buku yang Belum Pernah dipinjam (Data Tanpa Pasangan)
-- -----------------------------------------------------------------
SELECT b.id_buku, b.judul_buku, COUNT(pm.id_buku) AS baris_dipinjam
FROM buku b
LEFT JOIN peminjaman pm ON pm.id_buku = b.id_buku
GROUP BY b.id_buku, b.judul_buku
HAVING COUNT(pm.id_buku) = 0;

-- -----------------------------------------------------------------
-- D.4 Membuktikan Perkalian Kartesius vs JOIN dengan Syarat ON
-- -----------------------------------------------------------------
-- 1. Tanpa syarat ON (Perkalian Kartesius)
SELECT COUNT(*) AS jumlah_kartesius FROM peminjaman, buku;

-- 2. Dengan syarat ON yang benar
SELECT COUNT(*) AS jumlah_join_benar
FROM peminjaman pm
JOIN buku b ON b.id_buku = pm.id_buku;

-- -----------------------------------------------------------------
-- E. Latihan dan Modifikasi
-- -----------------------------------------------------------------
-- E.1 hasil data peminjaman bulan Oktober 2026 beserta nama petugas dan nama anggota.
SELECT pm.id_peminjaman, pm.tanggal_pinjam,
       pt.nama_petugas AS petugas,
       IFNULL(a.nama_anggota, 'Tidak Terdaftar') AS anggota
FROM peminjaman pm
JOIN petugas pt ON pt.id_petugas = pm.id_petugas
LEFT JOIN anggota a ON a.id_anggota = pm.id_anggota
WHERE pm.tanggal_pinjam >= '2026-10-01' AND pm.tanggal_pinjam < '2026-11-01';

-- E.2 Bukti AB-04:  melihat riwayat peminjaman buku tertentu beserta status_peminjaman, denda dan stok saat ini pada tabel buku
SELECT pm.id_peminjaman, pm.tanggal_pinjam, b.judul_buku,
       pm.status_peminjaman, pm.denda, b.stok AS stok_master_sekarang
FROM peminjaman pm
JOIN buku b ON b.id_buku = pm.id_buku
WHERE b.id_buku = 1
ORDER BY pm.tanggal_pinjam ASC;