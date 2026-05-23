<?php
require_once __DIR__ . '/../config/database.php';
$method = $_SERVER['REQUEST_METHOD'];
$action = $_GET['action'] ?? 'kandidat';

// GET kandidat or hasil
if ($method === 'GET') {
    try {
        $periode = $_GET['periode'] ?? '2026/2027';
        if ($action === 'hasil') {
            $sql = "SELECT k.*, COUNT(v.id) as jumlah_suara FROM kandidat_osis k LEFT JOIN voting_osis v ON k.id = v.kandidat_id AND v.periode = k.periode WHERE k.periode = ? AND k.is_active = 1 GROUP BY k.id ORDER BY jumlah_suara DESC";
            $stmt = $conn->prepare($sql);
            $stmt->execute([$periode]);
            $data = $stmt->fetchAll();
            // Count total voters
            $stmt2 = $conn->prepare("SELECT COUNT(*) as total FROM voting_osis WHERE periode = ?");
            $stmt2->execute([$periode]);
            $total = $stmt2->fetch();
            sendResponse(['success' => true, 'data' => $data, 'total_voters' => $total['total']]);
        } else {
            $stmt = $conn->prepare("SELECT * FROM kandidat_osis WHERE periode = ? AND is_active = 1 ORDER BY nomor_urut");
            $stmt->execute([$periode]);
            sendResponse(['success' => true, 'data' => $stmt->fetchAll()]);
        }
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
    }
}

// POST - vote (siswa) or create kandidat (admin)
if ($method === 'POST') {
    $user = validateToken();
    $data = getRequestBody();
    
    if ($action === 'vote') {
        requireRole($user, 'siswa');
        try {
            $stmt = $conn->prepare("SELECT id FROM siswa WHERE user_id = ?");
            $stmt->execute([$user['id']]);
            $siswa = $stmt->fetch();
            if (!$siswa) { sendResponse(['success' => false, 'message' => 'Data siswa tidak ditemukan'], 404); }
            
            // Check already voted
            $periode = $data['periode'] ?? '2026/2027';
            $stmt = $conn->prepare("SELECT id FROM voting_osis WHERE siswa_id = ? AND periode = ?");
            $stmt->execute([$siswa['id'], $periode]);
            if ($stmt->fetch()) { sendResponse(['success' => false, 'message' => 'Anda sudah memberikan suara'], 400); }
            
            $stmt = $conn->prepare("INSERT INTO voting_osis (siswa_id, kandidat_id, periode) VALUES (?, ?, ?)");
            $stmt->execute([$siswa['id'], $data['kandidat_id'], $periode]);
            sendResponse(['success' => true, 'message' => 'Vote berhasil dicatat'], 201);
        } catch(PDOException $e) {
            sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
        }
    } else {
        requireRole($user, 'admin');
        try {
            $stmt = $conn->prepare("INSERT INTO kandidat_osis (nama_ketua, nama_wakil, nomor_urut, visi, misi, kelas_ketua, kelas_wakil, periode) VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
            $stmt->execute([$data['nama_ketua'], $data['nama_wakil'], $data['nomor_urut'], $data['visi'] ?? '', $data['misi'] ?? '', $data['kelas_ketua'] ?? '', $data['kelas_wakil'] ?? '', $data['periode']]);
            sendResponse(['success' => true, 'message' => 'Kandidat berhasil ditambahkan'], 201);
        } catch(PDOException $e) {
            sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
        }
    }
}

if ($method === 'DELETE') {
    $user = validateToken();
    requireRole($user, 'admin');
    $id = $_GET['id'] ?? null;
    try {
        $conn->prepare("DELETE FROM kandidat_osis WHERE id = ?")->execute([$id]);
        sendResponse(['success' => true, 'message' => 'Kandidat berhasil dihapus']);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
    }
}
?>
