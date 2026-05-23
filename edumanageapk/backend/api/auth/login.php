<?php
require_once __DIR__ . '/../config/database.php';

$data = getRequestBody();

if (empty($data['username']) || empty($data['password'])) {
    sendResponse(['success' => false, 'message' => 'Username dan password harus diisi'], 400);
}

$username = $data['username'];
$password = $data['password'];

try {
    $stmt = $conn->prepare("SELECT id, username, password, nama_lengkap, role, foto, email, no_telp, is_active FROM users WHERE username = ?");
    $stmt->execute([$username]);
    $user = $stmt->fetch();

    if (!$user) {
        sendResponse(['success' => false, 'message' => 'Username tidak ditemukan'], 401);
    }

    if (!$user['is_active']) {
        sendResponse(['success' => false, 'message' => 'Akun tidak aktif'], 403);
    }

    // Verify password
    if (!password_verify($password, $user['password'])) {
        // Fallback for plain text passwords during development
        if ($password !== $user['password']) {
            sendResponse(['success' => false, 'message' => 'Password salah'], 401);
        }
    }

    // Remove password from response
    unset($user['password']);

    // Generate simple token (base64 encoded user data)
    $tokenData = [
        'id' => $user['id'],
        'username' => $user['username'],
        'role' => $user['role'],
        'timestamp' => time()
    ];
    $token = base64_encode(json_encode($tokenData));

    // Get additional data based on role
    $additionalData = [];
    if ($user['role'] === 'guru') {
        $stmt2 = $conn->prepare("SELECT * FROM guru WHERE user_id = ?");
        $stmt2->execute([$user['id']]);
        $additionalData = $stmt2->fetch() ?: [];
    } elseif ($user['role'] === 'siswa') {
        $stmt2 = $conn->prepare("SELECT s.*, k.nama_kelas, k.jurusan FROM siswa s LEFT JOIN kelas k ON s.kelas_id = k.id WHERE s.user_id = ?");
        $stmt2->execute([$user['id']]);
        $additionalData = $stmt2->fetch() ?: [];
    }

    sendResponse([
        'success' => true,
        'message' => 'Login berhasil',
        'token' => $token,
        'user' => $user,
        'detail' => $additionalData
    ]);

} catch(PDOException $e) {
    sendResponse(['success' => false, 'message' => 'Error: ' . $e->getMessage()], 500);
}
?>
