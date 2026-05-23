<?php
require_once __DIR__ . '/../config/database.php';

$method = $_SERVER['REQUEST_METHOD'];

// GET - Read jadwal
if ($method === 'GET') {
    try {
        $kelas_id = $_GET['kelas_id'] ?? null;
        $hari = $_GET['hari'] ?? null;
        
        $sql = "SELECT j.*, k.nama_kelas, m.nama as nama_mapel, m.kode as kode_mapel, u.nama_lengkap as nama_guru 
                FROM jadwal_pelajaran j 
                JOIN kelas k ON j.kelas_id = k.id 
                JOIN mata_pelajaran m ON j.mapel_id = m.id 
                JOIN users u ON j.guru_id = u.id";
        $params = [];
        $conditions = [];
        
        if ($kelas_id) {
            $conditions[] = "j.kelas_id = ?";
            $params[] = $kelas_id;
        }
        if ($hari) {
            $conditions[] = "j.hari = ?";
            $params[] = $hari;
        }
        
        if (!empty($conditions)) {
            $sql .= " WHERE " . implode(" AND ", $conditions);
        }
        
        $sql .= " ORDER BY FIELD(j.hari, 'Senin','Selasa','Rabu','Kamis','Jumat','Sabtu'), j.jam_mulai";
        
        $stmt = $conn->prepare($sql);
        $stmt->execute($params);
        $data = $stmt->fetchAll();
        
        sendResponse(['success' => true, 'data' => $data]);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => 'Error: ' . $e->getMessage()], 500);
    }
}

// POST - Create jadwal (admin/guru)
if ($method === 'POST') {
    $user = validateToken();
    requireRole($user, ['admin', 'guru']);
    $data = getRequestBody();
    
    try {
        $stmt = $conn->prepare("INSERT INTO jadwal_pelajaran (kelas_id, mapel_id, guru_id, hari, jam_mulai, jam_selesai, ruangan) VALUES (?, ?, ?, ?, ?, ?, ?)");
        $stmt->execute([
            $data['kelas_id'], $data['mapel_id'], $data['guru_id'],
            $data['hari'], $data['jam_mulai'], $data['jam_selesai'],
            $data['ruangan'] ?? ''
        ]);
        sendResponse(['success' => true, 'message' => 'Jadwal berhasil ditambahkan', 'id' => $conn->lastInsertId()], 201);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => 'Error: ' . $e->getMessage()], 500);
    }
}

// DELETE
if ($method === 'DELETE') {
    $user = validateToken();
    requireRole($user, ['admin', 'guru']);
    
    $id = $_GET['id'] ?? null;
    if (!$id) { $data = getRequestBody(); $id = $data['id'] ?? null; }
    
    try {
        $stmt = $conn->prepare("DELETE FROM jadwal_pelajaran WHERE id = ?");
        $stmt->execute([$id]);
        sendResponse(['success' => true, 'message' => 'Jadwal berhasil dihapus']);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => 'Error: ' . $e->getMessage()], 500);
    }
}
?>
