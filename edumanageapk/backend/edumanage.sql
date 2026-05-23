-- ============================================
-- EduManage Database Schema
-- Aplikasi Manajemen Organisasi Sekolah
-- ============================================

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET AUTOCOMMIT = 0;
START TRANSACTION;
SET time_zone = "+07:00";

-- Buat database
CREATE DATABASE IF NOT EXISTS `edumanage_apk` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `edumanage_apk`;

-- Drop existing tables to avoid conflicts during re-import
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS `voting_osis`;
DROP TABLE IF EXISTS `absensi`;
DROP TABLE IF EXISTS `nilai`;
DROP TABLE IF EXISTS `jadwal_pelajaran`;
DROP TABLE IF EXISTS `mata_pelajaran`;
DROP TABLE IF EXISTS `siswa`;
DROP TABLE IF EXISTS `kelas`;
DROP TABLE IF EXISTS `guru`;
DROP TABLE IF EXISTS `pengumuman`;
DROP TABLE IF EXISTS `kandidat_osis`;
DROP TABLE IF EXISTS `kalender_akademik`;
DROP TABLE IF EXISTS `profil_sekolah`;
DROP TABLE IF EXISTS `users`;
SET FOREIGN_KEY_CHECKS = 1;


-- ============================================
-- Tabel Users (Login semua role)
-- ============================================
CREATE TABLE `users` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `username` VARCHAR(50) NOT NULL UNIQUE,
  `password` VARCHAR(255) NOT NULL,
  `nama_lengkap` VARCHAR(100) NOT NULL,
  `role` ENUM('admin','guru','siswa') NOT NULL DEFAULT 'siswa',
  `foto` VARCHAR(255) DEFAULT NULL,
  `email` VARCHAR(100) DEFAULT NULL,
  `no_telp` VARCHAR(20) DEFAULT NULL,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Tabel Profil Sekolah
-- ============================================
CREATE TABLE `profil_sekolah` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `nama_sekolah` VARCHAR(200) NOT NULL,
  `alamat` TEXT,
  `telepon` VARCHAR(20),
  `email` VARCHAR(100),
  `website` VARCHAR(200),
  `kepala_sekolah` VARCHAR(100),
  `npsn` VARCHAR(20),
  `akreditasi` VARCHAR(5),
  `visi` TEXT,
  `misi` TEXT,
  `logo` VARCHAR(255),
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Tabel Pengumuman
-- ============================================
CREATE TABLE `pengumuman` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `judul` VARCHAR(200) NOT NULL,
  `isi` TEXT NOT NULL,
  `kategori` ENUM('umum','akademik','kegiatan','penting') DEFAULT 'umum',
  `is_pinned` TINYINT(1) DEFAULT 0,
  `created_by` INT(11) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`created_by`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Tabel Kelas
-- ============================================
CREATE TABLE `kelas` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `nama_kelas` VARCHAR(50) NOT NULL,
  `tingkat` INT(2) NOT NULL,
  `jurusan` VARCHAR(100),
  `wali_kelas_id` INT(11) DEFAULT NULL,
  `tahun_ajaran` VARCHAR(20) NOT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`wali_kelas_id`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Tabel Guru (Detail)
-- ============================================
CREATE TABLE `guru` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `user_id` INT(11) NOT NULL,
  `nip` VARCHAR(30),
  `nuptk` VARCHAR(30),
  `tempat_lahir` VARCHAR(100),
  `tanggal_lahir` DATE,
  `jenis_kelamin` ENUM('L','P') NOT NULL,
  `agama` VARCHAR(20),
  `alamat` TEXT,
  `pendidikan_terakhir` VARCHAR(50),
  `bidang_studi` VARCHAR(100),
  `status_kepegawaian` VARCHAR(50),
  `tahun_masuk` YEAR,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Tabel Siswa (Detail)
-- ============================================
CREATE TABLE `siswa` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `user_id` INT(11) NOT NULL,
  `nis` VARCHAR(20) NOT NULL,
  `nisn` VARCHAR(20),
  `kelas_id` INT(11),
  `tempat_lahir` VARCHAR(100),
  `tanggal_lahir` DATE,
  `jenis_kelamin` ENUM('L','P') NOT NULL,
  `agama` VARCHAR(20),
  `alamat` TEXT,
  `nama_orang_tua` VARCHAR(100),
  `no_telp_ortu` VARCHAR(20),
  `tahun_masuk` YEAR,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`kelas_id`) REFERENCES `kelas`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Tabel Mata Pelajaran
-- ============================================
CREATE TABLE `mata_pelajaran` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `kode` VARCHAR(10) NOT NULL,
  `nama` VARCHAR(100) NOT NULL,
  `guru_id` INT(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`guru_id`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Tabel Jadwal Pelajaran
-- ============================================
CREATE TABLE `jadwal_pelajaran` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `kelas_id` INT(11) NOT NULL,
  `mapel_id` INT(11) NOT NULL,
  `guru_id` INT(11) NOT NULL,
  `hari` ENUM('Senin','Selasa','Rabu','Kamis','Jumat','Sabtu') NOT NULL,
  `jam_mulai` TIME NOT NULL,
  `jam_selesai` TIME NOT NULL,
  `ruangan` VARCHAR(50),
  PRIMARY KEY (`id`),
  FOREIGN KEY (`kelas_id`) REFERENCES `kelas`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`mapel_id`) REFERENCES `mata_pelajaran`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`guru_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Tabel Kalender Akademik
-- ============================================
CREATE TABLE `kalender_akademik` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `judul` VARCHAR(200) NOT NULL,
  `deskripsi` TEXT,
  `tanggal_mulai` DATE NOT NULL,
  `tanggal_selesai` DATE,
  `jenis` ENUM('libur','ujian','kegiatan','lainnya') DEFAULT 'lainnya',
  `warna` VARCHAR(10) DEFAULT '#2196F3',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Tabel Nilai
-- ============================================
CREATE TABLE `nilai` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `siswa_id` INT(11) NOT NULL,
  `mapel_id` INT(11) NOT NULL,
  `guru_id` INT(11) NOT NULL,
  `jenis_nilai` ENUM('tugas','uts','uas','praktek','quiz') NOT NULL,
  `nilai` DECIMAL(5,2) NOT NULL,
  `keterangan` TEXT,
  `semester` INT(2) NOT NULL,
  `tahun_ajaran` VARCHAR(20) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`siswa_id`) REFERENCES `siswa`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`mapel_id`) REFERENCES `mata_pelajaran`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`guru_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Tabel Absensi
-- ============================================
CREATE TABLE `absensi` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `siswa_id` INT(11) NOT NULL,
  `tanggal` DATE NOT NULL,
  `status` ENUM('masuk','izin','sakit','alpha') NOT NULL,
  `keterangan` TEXT,
  `is_confirmed` TINYINT(1) DEFAULT 0,
  `confirmed_by` INT(11) DEFAULT NULL,
  `confirmed_at` TIMESTAMP NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`siswa_id`) REFERENCES `siswa`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`confirmed_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Tabel Kandidat OSIS
-- ============================================
CREATE TABLE `kandidat_osis` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `nama_ketua` VARCHAR(100) NOT NULL,
  `nama_wakil` VARCHAR(100) NOT NULL,
  `foto_ketua` VARCHAR(255),
  `foto_wakil` VARCHAR(255),
  `visi` TEXT,
  `misi` TEXT,
  `nomor_urut` INT(2) NOT NULL,
  `kelas_ketua` VARCHAR(50),
  `kelas_wakil` VARCHAR(50),
  `periode` VARCHAR(20) NOT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Tabel Voting OSIS
-- ============================================
CREATE TABLE `voting_osis` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `siswa_id` INT(11) NOT NULL,
  `kandidat_id` INT(11) NOT NULL,
  `periode` VARCHAR(20) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_vote` (`siswa_id`, `periode`),
  FOREIGN KEY (`siswa_id`) REFERENCES `siswa`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`kandidat_id`) REFERENCES `kandidat_osis`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- Sample Data
-- ============================================

-- Admin default (password: admin123)
INSERT INTO `users` (`id`, `username`, `password`, `nama_lengkap`, `role`, `email`) VALUES
(1, 'admin', 'admin123', 'Administrator', 'admin', 'admin@edumanage.sch.id');

-- Guru sample (password: guru123)
INSERT INTO `users` (`id`, `username`, `password`, `nama_lengkap`, `role`, `email`) VALUES
(2, 'guru1', 'guru123', 'Budi Santoso, S.Pd', 'guru', 'budi@edumanage.sch.id'),
(3, 'guru2', 'guru123', 'Siti Rahayu, M.Pd', 'guru', 'siti@edumanage.sch.id');

-- Siswa sample (password: siswa123)
INSERT INTO `users` (`id`, `username`, `password`, `nama_lengkap`, `role`, `email`) VALUES
(4, 'siswa1', 'siswa123', 'Ahmad Rizky', 'siswa', 'ahmad@edumanage.sch.id'),
(5, 'siswa2', 'siswa123', 'Putri Amelia', 'siswa', 'putri@edumanage.sch.id');

-- Profil Sekolah
INSERT INTO `profil_sekolah` (`nama_sekolah`, `alamat`, `telepon`, `email`, `kepala_sekolah`, `akreditasi`, `visi`, `misi`) VALUES
('SMK Negeri 1 EduManage', 'Jl. Pendidikan No. 1, Kota Bandung', '022-1234567', 'info@smkn1edumanage.sch.id', 'Dr. H. Suherman, M.Pd', 'A', 'Menjadi sekolah unggulan yang menghasilkan lulusan berkarakter, kompeten, dan berdaya saing global', 'Menyelenggarakan pendidikan berkualitas\nMengembangkan potensi peserta didik\nMembangun karakter yang berakhlak mulia\nMenjalin kerjasama dengan industri');

-- Kelas
INSERT INTO `kelas` (`id`, `nama_kelas`, `tingkat`, `jurusan`, `wali_kelas_id`, `tahun_ajaran`) VALUES
(1, 'X-PPLG-1', 1, 'PPLG', 2, '2025/2026'),
(2, 'X-DKV-1', 1, 'DKV', 3, '2025/2026'),
(3, 'XI-PPLG-1', 2, 'PPLG', 2, '2025/2026'),
(4, 'XI-DKV-1', 2, 'DKV', 3, '2025/2026');

-- Guru Detail
INSERT INTO `guru` (`id`, `user_id`, `nip`, `jenis_kelamin`, `bidang_studi`, `tahun_masuk`) VALUES
(1, 2, '198501152010011001', 'L', 'Pemrograman', 2010),
(2, 3, '199003202015032001', 'P', 'Desain Grafis', 2015);

-- Siswa Detail
INSERT INTO `siswa` (`id`, `user_id`, `nis`, `nisn`, `kelas_id`, `jenis_kelamin`, `tahun_masuk`) VALUES
(1, 4, '2024001', '0012345001', 1, 'L', 2024),
(2, 5, '2024002', '0012345002', 1, 'P', 2024);

-- Mata Pelajaran
INSERT INTO `mata_pelajaran` (`id`, `kode`, `nama`, `guru_id`) VALUES
(1, 'MTK', 'Matematika', 2),
(2, 'BIG', 'Bahasa Inggris', 3),
(3, 'PPLG', 'Pemrograman & Pengembangan Perangkat Lunak', 2),
(4, 'DKV', 'Desain Komunikasi Visual', 3),
(5, 'BIN', 'Bahasa Indonesia', 2),
(6, 'PKN', 'Pendidikan Kewarganegaraan', 3);

-- Jadwal
INSERT INTO `jadwal_pelajaran` (`kelas_id`, `mapel_id`, `guru_id`, `hari`, `jam_mulai`, `jam_selesai`, `ruangan`) VALUES
(1, 1, 2, 'Senin', '07:00:00', '08:30:00', 'R.101'),
(1, 3, 2, 'Senin', '08:30:00', '10:00:00', 'Lab Komputer 1'),
(1, 2, 3, 'Selasa', '07:00:00', '08:30:00', 'R.101'),
(1, 5, 2, 'Rabu', '07:00:00', '08:30:00', 'R.101'),
(1, 6, 3, 'Kamis', '07:00:00', '08:30:00', 'R.101');

-- Pengumuman
INSERT INTO `pengumuman` (`judul`, `isi`, `kategori`, `is_pinned`, `created_by`) VALUES
('Selamat Datang di EduManage', 'Selamat datang di aplikasi EduManage. Gunakan aplikasi ini untuk mengelola kegiatan sekolah.', 'umum', 1, 1),
('Jadwal UTS Semester Genap', 'Ujian Tengah Semester Genap akan dilaksanakan pada tanggal 10-15 Maret 2026.', 'akademik', 0, 1),
('Pemilihan Ketua OSIS 2026/2027', 'Pemilihan ketua OSIS periode 2026/2027 akan segera dilaksanakan. Bersiaplah untuk memberikan suaramu!', 'kegiatan', 1, 1);

-- Kalender
INSERT INTO `kalender_akademik` (`judul`, `deskripsi`, `tanggal_mulai`, `tanggal_selesai`, `jenis`, `warna`) VALUES
('UTS Semester Genap', 'Ujian Tengah Semester Genap 2025/2026', '2026-03-10', '2026-03-15', 'ujian', '#FF5722'),
('Libur Hari Raya', 'Libur Hari Raya Idul Fitri', '2026-03-29', '2026-04-07', 'libur', '#4CAF50'),
('Class Meeting', 'Kegiatan class meeting antar kelas', '2026-06-15', '2026-06-18', 'kegiatan', '#2196F3');

-- Kandidat OSIS
INSERT INTO `kandidat_osis` (`nama_ketua`, `nama_wakil`, `nomor_urut`, `visi`, `misi`, `kelas_ketua`, `kelas_wakil`, `periode`) VALUES
('Ahmad Rizky', 'Putri Amelia', 1, 'Menjadikan OSIS sebagai wadah kreativitas dan inovasi siswa', 'Mengadakan kegiatan yang bermanfaat\nMeningkatkan prestasi sekolah\nMempererat persatuan antar siswa', 'XI-PPLG-1', 'XI-DKV-1', '2026/2027'),
('Dimas Pratama', 'Anisa Putri', 2, 'Membangun OSIS yang transparan, kreatif, dan berprestasi', 'Membuat program kerja yang inovatif\nMeningkatkan keterlibatan siswa\nMenjaga kebersihan dan keindahan sekolah', 'XI-PPLG-1', 'XI-PPLG-1', '2026/2027');

COMMIT;
