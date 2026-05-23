<?php
require_once __DIR__ . '/../config/database.php';
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    try {
        $siswa_id = $_GET['siswa_id'] ?? null;
        $mapel_id = $_GET['mapel_id'] ?? null;
        $sql = "SELECT n.*, u_s.nama_lengkap as nama_siswa, m.nama as nama_mapel, u_g.nama_lengkap as nama_guru FROM nilai n JOIN siswa s ON n.siswa_id = s.id JOIN users u_s ON s.user_id = u_s.id JOIN mata_pelajaran m ON n.mapel_id = m.id JOIN users u_g ON n.guru_id = u_g.id";
        $params = [];
        $conds = [];
        if ($siswa_id) { $conds[] = "n.siswa_id = ?"; $params[] = $siswa_id; }
        if ($mapel_id) { $conds[] = "n.mapel_id = ?"; $params[] = $mapel_id; }
        if (!empty($conds)) { $sql .= " WHERE " . implode(" AND ", $conds); }
        $sql .= " ORDER BY n.created_at DESC";
        $stmt = $conn->prepare($sql);
        $stmt->execute($params);
        sendResponse(['success' => true, 'data' => $stmt->fetchAll()]);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
    }
}

if ($method === 'POST') {
    $user = validateToken();
    requireRole($user, 'guru');
    $data = getRequestBody();
    try {
        $stmt = $conn->prepare("INSERT INTO nilai (siswa_id, mapel_id, guru_id, jenis_nilai, nilai, keterangan, semester, tahun_ajaran) VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
        $stmt->execute([$data['siswa_id'], $data['mapel_id'], $user['id'], $data['jenis_nilai'], $data['nilai'], $data['keterangan'] ?? '', $data['semester'], $data['tahun_ajaran']]);
        sendResponse(['success' => true, 'message' => 'Nilai berhasil ditambahkan'], 201);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
    }
}

if ($method === 'PUT') {
    $user = validateToken();
    requireRole($user, 'guru');
    $data = getRequestBody();
    try {
        $stmt = $conn->prepare("UPDATE nilai SET nilai = ?, jenis_nilai = ?, keterangan = ? WHERE id = ?");
        $stmt->execute([$data['nilai'], $data['jenis_nilai'], $data['keterangan'] ?? '', $data['id']]);
        sendResponse(['success' => true, 'message' => 'Nilai berhasil diperbarui']);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
    }
}

if ($method === 'DELETE') {
    $user = validateToken();
    requireRole($user, 'guru');
    $id = $_GET['id'] ?? null;
    if (!$id) { $d = getRequestBody(); $id = $d['id'] ?? null; }
    try {
        $conn->prepare("DELETE FROM nilai WHERE id = ?")->execute([$id]);
        sendResponse(['success' => true, 'message' => 'Nilai berhasil dihapus']);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
    }
}
?>
