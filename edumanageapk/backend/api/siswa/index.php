<?php
require_once __DIR__ . '/../config/database.php';

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    try {
        $id = $_GET['id'] ?? null;
        $kelas_id = $_GET['kelas_id'] ?? null;
        $user_id = $_GET['user_id'] ?? null;
        
        $sql = "SELECT s.*, u.username, u.nama_lengkap, u.email, u.no_telp, u.foto, k.nama_kelas, k.jurusan FROM siswa s JOIN users u ON s.user_id = u.id LEFT JOIN kelas k ON s.kelas_id = k.id";
        $params = [];
        
        if ($id) { $sql .= " WHERE s.id = ?"; $params[] = $id; }
        elseif ($user_id) { $sql .= " WHERE s.user_id = ?"; $params[] = $user_id; }
        elseif ($kelas_id) { $sql .= " WHERE s.kelas_id = ?"; $params[] = $kelas_id; }
        
        $sql .= " ORDER BY u.nama_lengkap";
        $stmt = $conn->prepare($sql);
        $stmt->execute($params);
        $data = ($id || $user_id) ? $stmt->fetch() : $stmt->fetchAll();
        sendResponse(['success' => true, 'data' => $data]);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
    }
}

if ($method === 'POST') {
    $user = validateToken();
    requireRole($user, 'admin');
    $data = getRequestBody();
    try {
        $conn->beginTransaction();
        $hash = password_hash($data['password'] ?? 'siswa123', PASSWORD_DEFAULT);
        $stmt = $conn->prepare("INSERT INTO users (username, password, nama_lengkap, role, email, no_telp) VALUES (?, ?, ?, 'siswa', ?, ?)");
        $stmt->execute([$data['username'], $hash, $data['nama_lengkap'], $data['email'] ?? '', $data['no_telp'] ?? '']);
        $userId = $conn->lastInsertId();
        $stmt = $conn->prepare("INSERT INTO siswa (user_id, nis, nisn, kelas_id, tempat_lahir, tanggal_lahir, jenis_kelamin, agama, alamat, nama_orang_tua, no_telp_ortu, tahun_masuk) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
        $stmt->execute([$userId, $data['nis'], $data['nisn'] ?? '', $data['kelas_id'] ?? null, $data['tempat_lahir'] ?? '', $data['tanggal_lahir'] ?? null, $data['jenis_kelamin'], $data['agama'] ?? '', $data['alamat'] ?? '', $data['nama_orang_tua'] ?? '', $data['no_telp_ortu'] ?? '', $data['tahun_masuk'] ?? date('Y')]);
        $conn->commit();
        sendResponse(['success' => true, 'message' => 'Siswa berhasil ditambahkan'], 201);
    } catch(PDOException $e) {
        $conn->rollBack();
        sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
    }
}

if ($method === 'DELETE') {
    $user = validateToken();
    requireRole($user, 'admin');
    $id = $_GET['id'] ?? null;
    if (!$id) { $d = getRequestBody(); $id = $d['id'] ?? null; }
    try {
        $stmt = $conn->prepare("SELECT user_id FROM siswa WHERE id = ?");
        $stmt->execute([$id]);
        $s = $stmt->fetch();
        if ($s) { $conn->prepare("DELETE FROM users WHERE id = ?")->execute([$s['user_id']]); }
        sendResponse(['success' => true, 'message' => 'Siswa berhasil dihapus']);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
    }
}
?>
