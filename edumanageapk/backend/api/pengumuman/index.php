<?php
require_once __DIR__ . '/../config/database.php';

$method = $_SERVER['REQUEST_METHOD'];

// GET - Read pengumuman (all users)
if ($method === 'GET') {
    try {
        $id = $_GET['id'] ?? null;
        
        if ($id) {
            $stmt = $conn->prepare("SELECT p.*, u.nama_lengkap as author FROM pengumuman p JOIN users u ON p.created_by = u.id WHERE p.id = ?");
            $stmt->execute([$id]);
            $data = $stmt->fetch();
            sendResponse(['success' => true, 'data' => $data]);
        } else {
            $limit = $_GET['limit'] ?? 20;
            $stmt = $conn->prepare("SELECT p.*, u.nama_lengkap as author FROM pengumuman p JOIN users u ON p.created_by = u.id ORDER BY p.is_pinned DESC, p.created_at DESC LIMIT ?");
            $stmt->bindValue(1, (int)$limit, PDO::PARAM_INT);
            $stmt->execute();
            $data = $stmt->fetchAll();
            sendResponse(['success' => true, 'data' => $data]);
        }
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => 'Error: ' . $e->getMessage()], 500);
    }
}

// POST - Create pengumuman (admin only)
if ($method === 'POST') {
    $user = validateToken();
    requireRole($user, 'admin');
    $data = getRequestBody();
    
    if (empty($data['judul']) || empty($data['isi'])) {
        sendResponse(['success' => false, 'message' => 'Judul dan isi harus diisi'], 400);
    }
    
    try {
        $stmt = $conn->prepare("INSERT INTO pengumuman (judul, isi, kategori, is_pinned, created_by) VALUES (?, ?, ?, ?, ?)");
        $stmt->execute([
            $data['judul'], $data['isi'],
            $data['kategori'] ?? 'umum',
            $data['is_pinned'] ?? 0,
            $user['id']
        ]);
        sendResponse(['success' => true, 'message' => 'Pengumuman berhasil ditambahkan', 'id' => $conn->lastInsertId()], 201);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => 'Error: ' . $e->getMessage()], 500);
    }
}

// PUT - Update pengumuman (admin only)
if ($method === 'PUT') {
    $user = validateToken();
    requireRole($user, 'admin');
    $data = getRequestBody();
    
    if (empty($data['id'])) {
        sendResponse(['success' => false, 'message' => 'ID harus diisi'], 400);
    }
    
    try {
        $stmt = $conn->prepare("UPDATE pengumuman SET judul = ?, isi = ?, kategori = ?, is_pinned = ? WHERE id = ?");
        $stmt->execute([
            $data['judul'], $data['isi'],
            $data['kategori'] ?? 'umum',
            $data['is_pinned'] ?? 0,
            $data['id']
        ]);
        sendResponse(['success' => true, 'message' => 'Pengumuman berhasil diperbarui']);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => 'Error: ' . $e->getMessage()], 500);
    }
}

// DELETE - Delete pengumuman (admin only)
if ($method === 'DELETE') {
    $user = validateToken();
    requireRole($user, 'admin');
    
    $id = $_GET['id'] ?? null;
    if (!$id) {
        $data = getRequestBody();
        $id = $data['id'] ?? null;
    }
    
    if (!$id) {
        sendResponse(['success' => false, 'message' => 'ID harus diisi'], 400);
    }
    
    try {
        $stmt = $conn->prepare("DELETE FROM pengumuman WHERE id = ?");
        $stmt->execute([$id]);
        sendResponse(['success' => true, 'message' => 'Pengumuman berhasil dihapus']);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => 'Error: ' . $e->getMessage()], 500);
    }
}
?>
