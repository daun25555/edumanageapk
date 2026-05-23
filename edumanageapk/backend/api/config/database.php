<?php
// ============================================
// Database Configuration - EduManage
// ============================================

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

$host = 'localhost';
$dbname = 'edumanage_apk';
$username = 'root';
$password = '';

try {
    $conn = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8mb4", $username, $password);
    $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $conn->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
} catch(PDOException $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Database connection failed: ' . $e->getMessage()
    ]);
    exit();
}

// Helper function to send JSON response
function sendResponse($data, $statusCode = 200) {
    http_response_code($statusCode);
    echo json_encode($data, JSON_UNESCAPED_UNICODE);
    exit();
}

// Helper function to get JSON body
function getRequestBody() {
    $input = file_get_contents('php://input');
    return json_decode($input, true) ?? [];
}

// Simple token validation
function validateToken() {
    $headers = getallheaders();
    $token = $headers['Authorization'] ?? $headers['authorization'] ?? '';
    $token = str_replace('Bearer ', '', $token);
    
    if (empty($token)) {
        sendResponse(['success' => false, 'message' => 'Token tidak ditemukan'], 401);
    }
    
    // Decode simple base64 token
    $decoded = base64_decode($token);
    $userData = json_decode($decoded, true);
    
    if (!$userData || !isset($userData['id'])) {
        sendResponse(['success' => false, 'message' => 'Token tidak valid'], 401);
    }
    
    return $userData;
}

// Check role
function requireRole($user, $roles) {
    if (!in_array($user['role'], (array)$roles)) {
        sendResponse(['success' => false, 'message' => 'Akses ditolak. Role tidak sesuai.'], 403);
    }
}
?>
