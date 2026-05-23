<?php
require_once __DIR__ . '/../config/database.php';
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    try {
        $siswa_id = $_GET['siswa_id'] ?? null;
        $tanggal = $_GET['tanggal'] ?? null;
        $kelas_id = $_GET['kelas_id'] ?? null;
        $sql = "SELECT a.*, u.nama_lengkap as nama_siswa, s.nis, k.nama_kelas, uc.nama_lengkap as confirmed_by_name FROM absensi a JOIN siswa s ON a.siswa_id = s.id JOIN users u ON s.user_id = u.id LEFT JOIN kelas k ON s.kelas_id = k.id LEFT JOIN users uc ON a.confirmed_by = uc.id";
        $params = [];
        $conds = [];
        if ($siswa_id) { $conds[] = "a.siswa_id = ?"; $params[] = $siswa_id; }
        if ($tanggal) { $conds[] = "a.tanggal = ?"; $params[] = $tanggal; }
        if ($kelas_id) { $conds[] = "s.kelas_id = ?"; $params[] = $kelas_id; }
        if (!empty($conds)) { $sql .= " WHERE " . implode(" AND ", $conds); }
        $sql .= " ORDER BY a.tanggal DESC, u.nama_lengkap";
        $stmt = $conn->prepare($sql);
        $stmt->execute($params);
        sendResponse(['success' => true, 'data' => $stmt->fetchAll()]);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
    }
}

// Siswa melakukan absensi
if ($method === 'POST') {
    $user = validateToken();
    requireRole($user, 'siswa');
    $data = getRequestBody();
    try {
        // Get siswa_id from user_id
        $stmt = $conn->prepare("SELECT id FROM siswa WHERE user_id = ?");
        $stmt->execute([$user['id']]);
        $siswa = $stmt->fetch();
        if (!$siswa) { sendResponse(['success' => false, 'message' => 'Data siswa tidak ditemukan'], 404); }
        
        // Check if already absent today
        $today = date('Y-m-d');
        $stmt = $conn->prepare("SELECT id FROM absensi WHERE siswa_id = ? AND tanggal = ?");
        $stmt->execute([$siswa['id'], $today]);
        if ($stmt->fetch()) { sendResponse(['success' => false, 'message' => 'Anda sudah melakukan absensi hari ini'], 400); }
        
        $stmt = $conn->prepare("INSERT INTO absensi (siswa_id, tanggal, status, keterangan) VALUES (?, ?, ?, ?)");
        $stmt->execute([$siswa['id'], $today, $data['status'], $data['keterangan'] ?? '']);
        sendResponse(['success' => true, 'message' => 'Absensi berhasil dicatat'], 201);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
    }
}

// Guru konfirmasi absensi
if ($method === 'PUT') {
    $user = validateToken();
    requireRole($user, 'guru');
    $data = getRequestBody();
    try {
        $stmt = $conn->prepare("UPDATE absensi SET is_confirmed = 1, confirmed_by = ?, confirmed_at = NOW() WHERE id = ?");
        $stmt->execute([$user['id'], $data['id']]);
        sendResponse(['success' => true, 'message' => 'Absensi berhasil dikonfirmasi']);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
    }
}
?>
