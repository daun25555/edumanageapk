<?php
require_once __DIR__ . '/../config/database.php';
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    try {
        $id = $_GET['id'] ?? null;
        $sql = "SELECT g.*, u.username, u.nama_lengkap, u.email, u.no_telp, u.foto FROM guru g JOIN users u ON g.user_id = u.id";
        $params = [];
        if ($id) { $sql .= " WHERE g.id = ?"; $params[] = $id; }
        $sql .= " ORDER BY u.nama_lengkap";
        $stmt = $conn->prepare($sql);
        $stmt->execute($params);
        $data = $id ? $stmt->fetch() : $stmt->fetchAll();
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
        $hash = password_hash($data['password'] ?? 'guru123', PASSWORD_DEFAULT);
        $stmt = $conn->prepare("INSERT INTO users (username, password, nama_lengkap, role, email, no_telp) VALUES (?, ?, ?, 'guru', ?, ?)");
        $stmt->execute([$data['username'], $hash, $data['nama_lengkap'], $data['email'] ?? '', $data['no_telp'] ?? '']);
        $userId = $conn->lastInsertId();
        $stmt = $conn->prepare("INSERT INTO guru (user_id, nip, nuptk, tempat_lahir, tanggal_lahir, jenis_kelamin, agama, alamat, pendidikan_terakhir, bidang_studi, status_kepegawaian, tahun_masuk) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
        $stmt->execute([$userId, $data['nip'] ?? '', $data['nuptk'] ?? '', $data['tempat_lahir'] ?? '', $data['tanggal_lahir'] ?? null, $data['jenis_kelamin'], $data['agama'] ?? '', $data['alamat'] ?? '', $data['pendidikan_terakhir'] ?? '', $data['bidang_studi'] ?? '', $data['status_kepegawaian'] ?? '', $data['tahun_masuk'] ?? date('Y')]);
        $conn->commit();
        sendResponse(['success' => true, 'message' => 'Guru berhasil ditambahkan'], 201);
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
        $stmt = $conn->prepare("SELECT user_id FROM guru WHERE id = ?");
        $stmt->execute([$id]);
        $g = $stmt->fetch();
        if ($g) { $conn->prepare("DELETE FROM users WHERE id = ?")->execute([$g['user_id']]); }
        sendResponse(['success' => true, 'message' => 'Guru berhasil dihapus']);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
    }
}
?>
