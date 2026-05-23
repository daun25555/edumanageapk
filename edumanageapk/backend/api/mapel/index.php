<?php
require_once __DIR__ . '/../config/database.php';

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    try {
        $stmt = $conn->query("SELECT m.*, u.nama_lengkap as nama_guru FROM mata_pelajaran m LEFT JOIN users u ON m.guru_id = u.id ORDER BY m.nama");
        sendResponse(['success' => true, 'data' => $stmt->fetchAll()]);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => $e->getMessage()], 500);
    }
}
?>
