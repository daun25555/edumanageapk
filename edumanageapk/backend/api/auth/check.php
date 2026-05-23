<?php
require_once __DIR__ . '/../config/database.php';

$user = validateToken();

try {
    // Get fresh user data
    $stmt = $conn->prepare("SELECT id, username, nama_lengkap, role, foto, email, no_telp, is_active FROM users WHERE id = ?");
    $stmt->execute([$user['id']]);
    $userData = $stmt->fetch();

    if (!$userData) {
        sendResponse(['success' => false, 'message' => 'User tidak ditemukan'], 404);
    }

    $additionalData = [];
    if ($userData['role'] === 'guru') {
        $stmt2 = $conn->prepare("SELECT * FROM guru WHERE user_id = ?");
        $stmt2->execute([$userData['id']]);
        $additionalData = $stmt2->fetch() ?: [];
    } elseif ($userData['role'] === 'siswa') {
        $stmt2 = $conn->prepare("SELECT s.*, k.nama_kelas, k.jurusan FROM siswa s LEFT JOIN kelas k ON s.kelas_id = k.id WHERE s.user_id = ?");
        $stmt2->execute([$userData['id']]);
        $additionalData = $stmt2->fetch() ?: [];
    }

    sendResponse([
        'success' => true,
        'user' => $userData,
        'detail' => $additionalData
    ]);

} catch(PDOException $e) {
    sendResponse(['success' => false, 'message' => 'Error: ' . $e->getMessage()], 500);
}
?>
