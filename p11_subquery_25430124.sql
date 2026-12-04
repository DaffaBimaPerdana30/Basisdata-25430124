-- ===========================================================
-- MODUL 11         : SUBQUERY dan OPERASI HIMPUNAN
-- Nama             : Daffa Bima Perdana
-- NIM              : 25430124
-- Kelas            : D
-- ===========================================================


-- BAGIAN 3 HASIL LANGKAH PERCOBAAN
-- USE perpus_124;

-- D.1 Subquery skalar: Buku dengan stok di atas rata-rata semua buku
SELECT id_buku, judul_buku, stok
FROM buku
WHERE stok > (SELECT AVG(stok) FROM buku)
ORDER BY stok DESC;

-- D.2 Perbandingan NOT IN dan NOT EXISTS (anggota tanpa riwayat peminjaman)
-- Cara 1: NOT IN (hasil 0 baris jika subquery mengandung NULL)
SELECT id_anggota, nama_anggota
FROM anggota
WHERE id_anggota NOT IN (SELECT id_anggota FROM peminjaman);

-- Cara 2: NOT EXISTS (anggota tanpa riwayat peminjaman)
SELECT a.id_anggota, a.nama_anggota, a.email
FROM anggota a
WHERE NOT EXISTS (
    SELECT 1
    FROM peminjaman p
    WHERE p.id_anggota = a.id_anggota
);

-- D.3 Tabel turunan: Rata-rata jumlah peminjaman per anggota
SELECT ROUND(AVG(t.total), 0) AS rata_peminjaman
FROM (
    SELECT p.id_anggota,
           COUNT(*) AS total
    FROM peminjaman p
    GROUP BY p.id_anggota
) AS t;

-- D.4 Operasi himpunan: INTERSECT dan EXCEPT pada id_buku
SELECT id_buku
FROM buku
INTERSECT
SELECT id_buku
FROM peminjaman;

SELECT id_buku
FROM buku
EXCEPT
SELECT id_buku
FROM peminjaman;

-- ======================================================
-- MILESTONE PROYEK 11-TUGAS MANDIRI: SUBQUERY DAN OPERASI HIMPUNAN (db_perpustakaan)
-- ======================================================
USE perpus_124;

-- Kueri 1 [Subquery skalar - KI-01]: Buku dengan stok di atas rata-rata stok seluruh buku
SELECT b.id_buku,
       b.judul_buku,
       k.nama_kategori,
       b.stok
FROM buku b
JOIN kategori k ON k.id_kategori = b.id_kategori
WHERE b.stok > (SELECT AVG(stok) FROM buku)
ORDER BY b.stok DESC;

-- Kueri 2 [NOT EXISTS - KI-02]: Anggota yang belum pernah melakukan transaksi peminjaman
SELECT a.id_anggota,
       a.nama_anggota,
       a.email
FROM anggota a
WHERE NOT EXISTS (
    SELECT 1
    FROM peminjaman p
    WHERE p.id_anggota = a.id_anggota
);

-- Kueri 3 [Tabel turunan di FROM - KI-03]: Rata-rata jumlah transaksi peminjaman per anggota
SELECT ROUND(AVG(rekap.jumlah_peminjaman), 2) AS rata_peminjaman_per_anggota
FROM (
    SELECT id_anggota,
           COUNT(*) AS jumlah_peminjaman
    FROM peminjaman
    GROUP BY id_anggota
) AS rekap;

-- Kueri 4 [Operasi himpunan INTERSECT - KI-04]: ID buku yang ada di katalog buku
-- sekaligus pernah tercatat pada transaksi peminjaman
SELECT id_buku
FROM buku
INTERSECT
SELECT id_buku
FROM peminjaman;

-- Kueri 5 [Operasi himpunan EXCEPT - KI-05]: ID buku yang terdaftar di tabel buku
-- tetapi belum pernah dipinjam pada tabel peminjaman
SELECT id_buku
FROM buku
EXCEPT
SELECT id_buku
FROM peminjaman;

-- Uji jebakan NOT IN pada data proyek db_perpustakaan
-- Kasus: Menguji perbandingan NOT IN ketika subquery berpotensi menghasilkan nilai NULL
SELECT id_buku,
       judul_buku
FROM buku
WHERE id_buku NOT IN (
    SELECT CASE WHEN tanggal_kembali IS NULL THEN NULL ELSE id_buku END
    FROM peminjaman
);