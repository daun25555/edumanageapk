<?php
require_once __DIR__ . '/../config/database.php';

$method = $_SERVER['REQUEST_METHOD'];

// GET - Read kalender akademik
if ($method === 'GET') {
    try {
        $bulan = $_GET['bulan'] ?? null;
        $tahun = $_GET['tahun'] ?? null;
        
        $sql = "SELECT * FROM kalender_akademik";
        $params = [];
        
        if ($bulan && $tahun) {
            $sql .= " WHERE (MONTH(tanggal_mulai) = ? AND YEAR(tanggal_mulai) = ?) OR (MONTH(tanggal_selesai) = ? AND YEAR(tanggal_selesai) = ?)";
            $params = [$bulan, $tahun, $bulan, $tahun];
        }
        
        $sql .= " ORDER BY tanggal_mulai";
        
        $stmt = $conn->prepare($sql);
        $stmt->execute($params);
        $data = $stmt->fetchAll();
        
        sendResponse(['success' => true, 'data' => $data]);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => 'Error: ' . $e->getMessage()], 500);
    }
}

// POST - Create event (admin)
if ($method === 'POST') {
    $user = validateToken();
    requireRole($user, 'admin');
    $data = getRequestBody();
    
    try {
        $stmt = $conn->prepare("INSERT INTO kalender_akademik (judul, deskripsi, tanggal_mulai, tanggal_selesai, jenis, warna) VALUES (?, ?, ?, ?, ?, ?)");
        $stmt->execute([
            $data['judul'], $data['deskripsi'] ?? '',
            $data['tanggal_mulai'], $data['tanggal_selesai'] ?? $data['tanggal_mulai'],
            $data['jenis'] ?? 'lainnya', $data['warna'] ?? '#2196F3'
        ]);
        sendResponse(['success' => true, 'message' => 'Event berhasil ditambahkan', 'id' => $conn->lastInsertId()], 201);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => 'Error: ' . $e->getMessage()], 500);
    }
}

// DELETE
if ($method === 'DELETE') {
    $user = validateToken();
    requireRole($user, 'admin');
    
    $id = $_GET['id'] ?? null;
    if (!$id) { $data = getRequestBody(); $id = $data['id'] ?? null; }
    
    try {
        $stmt = $conn->prepare("DELETE FROM kalender_akademik WHERE id = ?");
        $stmt->execute([$id]);
        sendResponse(['success' => true, 'message' => 'Event berhasil dihapus']);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => 'Error: ' . $e->getMessage()], 500);
    }
}
?>
