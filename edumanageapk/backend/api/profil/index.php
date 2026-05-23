<?php
require_once __DIR__ . '/../config/database.php';

// Read profil sekolah - accessible by all
if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    try {
        $stmt = $conn->query("SELECT * FROM profil_sekolah LIMIT 1");
        $profil = $stmt->fetch();
        
        if ($profil) {
            sendResponse(['success' => true, 'data' => $profil]);
        } else {
            sendResponse(['success' => false, 'message' => 'Profil sekolah belum diisi'], 404);
        }
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => 'Error: ' . $e->getMessage()], 500);
    }
}

// Update profil - admin only
if ($_SERVER['REQUEST_METHOD'] === 'POST' || $_SERVER['REQUEST_METHOD'] === 'PUT') {
    $user = validateToken();
    requireRole($user, 'admin');
    
    $data = getRequestBody();
    
    try {
        // Check if profil exists
        $stmt = $conn->query("SELECT id FROM profil_sekolah LIMIT 1");
        $existing = $stmt->fetch();
        
        if ($existing) {
            $stmt = $conn->prepare("UPDATE profil_sekolah SET 
                nama_sekolah = ?, alamat = ?, telepon = ?, email = ?, website = ?,
                kepala_sekolah = ?, npsn = ?, akreditasi = ?, visi = ?, misi = ?
                WHERE id = ?");
            $stmt->execute([
                $data['nama_sekolah'] ?? '', $data['alamat'] ?? '', $data['telepon'] ?? '',
                $data['email'] ?? '', $data['website'] ?? '', $data['kepala_sekolah'] ?? '',
                $data['npsn'] ?? '', $data['akreditasi'] ?? '', $data['visi'] ?? '',
                $data['misi'] ?? '', $existing['id']
            ]);
        } else {
            $stmt = $conn->prepare("INSERT INTO profil_sekolah (nama_sekolah, alamat, telepon, email, website, kepala_sekolah, npsn, akreditasi, visi, misi) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
            $stmt->execute([
                $data['nama_sekolah'] ?? '', $data['alamat'] ?? '', $data['telepon'] ?? '',
                $data['email'] ?? '', $data['website'] ?? '', $data['kepala_sekolah'] ?? '',
                $data['npsn'] ?? '', $data['akreditasi'] ?? '', $data['visi'] ?? '',
                $data['misi'] ?? ''
            ]);
        }
        
        sendResponse(['success' => true, 'message' => 'Profil sekolah berhasil diperbarui']);
    } catch(PDOException $e) {
        sendResponse(['success' => false, 'message' => 'Error: ' . $e->getMessage()], 500);
    }
}
?>
