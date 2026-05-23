<?php
require_once __DIR__ . '/../config/database.php';

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    try {
        $stmt = $conn->query("SELECT id, nama_kelas, tingkat, jurusan, tahun_ajaran FROM kelas ORDER BY tingkat, nama_kelas");
        sendResponse(['success' => true, 'data' => $stmt->fetchAll()]);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
    }
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $user = validateToken();
    requireRole($user, 'admin');
    $data = getRequestBody();
    try {
        $stmt = $conn->prepare("INSERT INTO kelas (nama_kelas, tingkat, jurusan, tahun_ajaran) VALUES (?, ?, ?, ?)");
        $stmt->execute([$data['nama_kelas'], $data['tingkat'], $data['jurusan'] ?? '', $data['tahun_ajaran']]);
        sendResponse(['success' => true, 'message' => 'Kelas berhasil ditambahkan'], 201);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
    }
}
?>
