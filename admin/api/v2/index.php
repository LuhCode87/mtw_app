<?php
// Enhanced MTW Admin API v2
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json");

// Database configuration
$host = 'localhost';
$dbname = 'mtw_admin';
$username = 'root';
$password = '';

// Database connection
try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8", $username, $password);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
} catch(PDOException $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Database connection failed: ' . $e->getMessage()]);
    exit();
}

// Handle preflight requests
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Request method and URI
$method = $_SERVER['REQUEST_METHOD'];
$request_uri = $_SERVER['REQUEST_URI'];
$path = parse_url($request_uri, PHP_URL_PATH);
$path_parts = explode('/', trim($path, '/'));

// API versioning
if ($path_parts[0] !== 'api' || $path_parts[1] !== 'v2') {
    http_response_code(404);
    echo json_encode(['success' => false, 'message' => 'API version not found']);
    exit();
}

// Remove api/v2 from path
array_shift($path_parts);
array_shift($path_parts);

// Main routing
switch ($method) {
    case 'GET':
        handleGetRequest($path_parts);
        break;
    case 'POST':
        handlePostRequest($path_parts);
        break;
    case 'PUT':
        handlePutRequest($path_parts);
        break;
    case 'DELETE':
        handleDeleteRequest($path_parts);
        break;
    default:
        http_response_code(405);
        echo json_encode(['success' => false, 'message' => 'Method not allowed']);
}

// GET Request Handler
function handleGetRequest($path_parts) {
    global $pdo;
    
    switch ($path_parts[0] ?? '') {
        case 'dashboard':
            getDashboardStats($pdo);
            break;
        case 'members':
            if (isset($path_parts[1]) && is_numeric($path_parts[1])) {
                getMemberById($pdo, $path_parts[1]);
            } else {
                getMembers($pdo);
            }
            break;
        case 'complaints':
            if (isset($path_parts[1]) && is_numeric($path_parts[1])) {
                getComplaintById($pdo, $path_parts[1]);
            } else {
                getComplaints($pdo);
            }
            break;
        case 'messages':
            if (isset($path_parts[1]) && is_numeric($path_parts[1])) {
                getMessageById($pdo, $path_parts[1]);
            } else {
                getMessages($pdo);
            }
            break;
        case 'stats':
            getStatistics($pdo);
            break;
        default:
            http_response_code(404);
            echo json_encode(['success' => false, 'message' => 'Endpoint not found']);
    }
}

// POST Request Handler
function handlePostRequest($path_parts) {
    global $pdo;
    
    switch ($path_parts[0] ?? '') {
        case 'auth':
            if ($path_parts[1] === 'login') {
                login($pdo);
            } elseif ($path_parts[1] === 'logout') {
                logout();
            }
            break;
        case 'members':
            createMember($pdo);
            break;
        case 'complaints':
            createComplaint($pdo);
            break;
        case 'messages':
            createMessage($pdo);
            break;
        default:
            http_response_code(404);
            echo json_encode(['success' => false, 'message' => 'Endpoint not found']);
    }
}

// PUT Request Handler
function handlePutRequest($path_parts) {
    global $pdo;
    
    switch ($path_parts[0] ?? '') {
        case 'members':
            if (isset($path_parts[1]) && is_numeric($path_parts[1])) {
                updateMember($pdo, $path_parts[1]);
            }
            break;
        case 'complaints':
            if (isset($path_parts[1]) && is_numeric($path_parts[1])) {
                updateComplaint($pdo, $path_parts[1]);
            }
            break;
        case 'messages':
            if (isset($path_parts[1]) && is_numeric($path_parts[1])) {
                updateMessage($pdo, $path_parts[1]);
            }
            break;
        default:
            http_response_code(404);
            echo json_encode(['success' => false, 'message' => 'Endpoint not found']);
    }
}

// DELETE Request Handler
function handleDeleteRequest($path_parts) {
    global $pdo;
    
    switch ($path_parts[0] ?? '') {
        case 'members':
            if (isset($path_parts[1]) && is_numeric($path_parts[1])) {
                deleteMember($pdo, $path_parts[1]);
            }
            break;
        case 'complaints':
            if (isset($path_parts[1]) && is_numeric($path_parts[1])) {
                deleteComplaint($pdo, $path_parts[1]);
            }
            break;
        case 'messages':
            if (isset($path_parts[1]) && is_numeric($path_parts[1])) {
                deleteMessage($pdo, $path_parts[1]);
            }
            break;
        default:
            http_response_code(404);
            echo json_encode(['success' => false, 'message' => 'Endpoint not found']);
    }
}

// Dashboard Statistics
function getDashboardStats($pdo) {
    try {
        $stats = [
            'total_members' => $pdo->query("SELECT COUNT(*) FROM members")->fetchColumn(),
            'total_complaints' => $pdo->query("SELECT COUNT(*) FROM complaints")->fetchColumn(),
            'pending_complaints' => $pdo->query("SELECT COUNT(*) FROM complaints WHERE status = 'pending'")->fetchColumn(),
            'resolved_complaints' => $pdo->query("SELECT COUNT(*) FROM complaints WHERE status = 'resolved'")->fetchColumn(),
            'total_messages' => $pdo->query("SELECT COUNT(*) FROM messages")->fetchColumn(),
            'recent_complaints' => $pdo->query("SELECT * FROM complaints ORDER BY created_at DESC LIMIT 5")->fetchAll()
        ];
        
        echo json_encode(['success' => true, 'data' => $stats]);
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

// Members CRUD
function getMembers($pdo) {
    try {
        $page = isset($_GET['page']) ? max(1, intval($_GET['page'])) : 1;
        $limit = isset($_GET['limit']) ? max(1, intval($_GET['limit'])) : 10;
        $offset = ($page - 1) * $limit;
        
        $stmt = $pdo->prepare("SELECT * FROM members ORDER BY created_at DESC LIMIT ? OFFSET ?");
        $stmt->execute([$limit, $offset]);
        $members = $stmt->fetchAll();
        
        $total = $pdo->query("SELECT COUNT(*) FROM members")->fetchColumn();
        
        echo json_encode([
            'success' => true,
            'data' => [
                'data' => $members,
                'pagination' => [
                    'current_page' => $page,
                    'per_page' => $limit,
                    'total' => $total,
                    'total_pages' => ceil($total / $limit)
                ]
            ]
        ]);
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function getMemberById($pdo, $id) {
    try {
        $stmt = $pdo->prepare("SELECT * FROM members WHERE id = ?");
        $stmt->execute([$id]);
        $member = $stmt->fetch();
        
        if ($member) {
            echo json_encode(['success' => true, 'data' => $member]);
        } else {
            echo json_encode(['success' => false, 'message' => 'Member not found']);
        }
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function createMember($pdo) {
    $input = json_decode(file_get_contents('php://input'), true);
    
    try {
        $stmt = $pdo->prepare("INSERT INTO members (name, email, phone, status, created_at) VALUES (?, ?, ?, ?, NOW())");
        $stmt->execute([
            $input['name'] ?? '',
            $input['email'] ?? '',
            $input['phone'] ?? '',
            $input['status'] ?? 'active'
        ]);
        
        $member_id = $pdo->lastInsertId();
        echo json_encode(['success' => true, 'data' => ['id' => $member_id], 'message' => 'Member created successfully']);
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function updateMember($pdo, $id) {
    $input = json_decode(file_get_contents('php://input'), true);
    
    try {
        $stmt = $pdo->prepare("UPDATE members SET name = ?, email = ?, phone = ?, status = ? WHERE id = ?");
        $stmt->execute([
            $input['name'] ?? '',
            $input['email'] ?? '',
            $input['phone'] ?? '',
            $input['status'] ?? 'active',
            $id
        ]);
        
        echo json_encode(['success' => true, 'message' => 'Member updated successfully']);
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function deleteMember($pdo, $id) {
    try {
        $stmt = $pdo->prepare("DELETE FROM members WHERE id = ?");
        $stmt->execute([$id]);
        
        echo json_encode(['success' => true, 'message' => 'Member deleted successfully']);
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

// Complaints CRUD
function getComplaints($pdo) {
    try {
        $page = isset($_GET['page']) ? max(1, intval($_GET['page'])) : 1;
        $limit = isset($_GET['limit']) ? max(1, intval($_GET['limit'])) : 10;
        $offset = ($page - 1) * $limit;
        
        $stmt = $pdo->prepare("SELECT * FROM complaints ORDER BY created_at DESC LIMIT ? OFFSET ?");
        $stmt->execute([$limit, $offset]);
        $complaints = $stmt->fetchAll();
        
        $total = $pdo->query("SELECT COUNT(*) FROM complaints")->fetchColumn();
        
        echo json_encode([
            'success' => true,
            'data' => [
                'data' => $complaints,
                'pagination' => [
                    'current_page' => $page,
                    'per_page' => $limit,
                    'total' => $total,
                    'total_pages' => ceil($total / $limit)
                ]
            ]
        ]);
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function getComplaintById($pdo, $id) {
    try {
        $stmt = $pdo->prepare("SELECT * FROM complaints WHERE id = ?");
        $stmt->execute([$id]);
        $complaint = $stmt->fetch();
        
        if ($complaint) {
            echo json_encode(['success' => true, 'data' => $complaint]);
        } else {
            echo json_encode(['success' => false, 'message' => 'Complaint not found']);
        }
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function createComplaint($pdo) {
    $input = json_decode(file_get_contents('php://input'), true);
    
    try {
        $stmt = $pdo->prepare("INSERT INTO complaints (title, description, status, priority, category, created_at) VALUES (?, ?, ?, ?, ?, NOW())");
        $stmt->execute([
            $input['title'] ?? '',
            $input['description'] ?? '',
            $input['status'] ?? 'pending',
            $input['priority'] ?? 'medium',
            $input['category'] ?? 'general'
        ]);
        
        $complaint_id = $pdo->lastInsertId();
        echo json_encode(['success' => true, 'data' => ['id' => $complaint_id], 'message' => 'Complaint created successfully']);
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function updateComplaint($pdo, $id) {
    $input = json_decode(file_get_contents('php://input'), true);
    
    try {
        $stmt = $pdo->prepare("UPDATE complaints SET title = ?, description = ?, status = ?, priority = ?, category = ? WHERE id = ?");
        $stmt->execute([
            $input['title'] ?? '',
            $input['description'] ?? '',
            $input['status'] ?? 'pending',
            $input['priority'] ?? 'medium',
            $input['category'] ?? 'general',
            $id
        ]);
        
        echo json_encode(['success' => true, 'message' => 'Complaint updated successfully']);
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function deleteComplaint($pdo, $id) {
    try {
        $stmt = $pdo->prepare("DELETE FROM complaints WHERE id = ?");
        $stmt->execute([$id]);
        
        echo json_encode(['success' => true, 'message' => 'Complaint deleted successfully']);
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

// Authentication
function login($pdo) {
    $input = json_decode(file_get_contents('php://input'), true);
    
    $username = $input['username'] ?? '';
    $password = $input['password'] ?? '';
    
    try {
        $stmt = $pdo->prepare("SELECT * FROM admins WHERE username = ?");
        $stmt->execute([$username]);
        $admin = $stmt->fetch();
        
        if ($admin && password_verify($password, $admin['password'])) {
            $token = bin2hex(random_bytes(32));
            echo json_encode([
                'success' => true,
                'data' => [
                    'token' => $token,
                    'user' => [
                        'id' => $admin['id'],
                        'username' => $admin['username'],
                        'email' => $admin['email']
                    ]
                ],
                'message' => 'Login successful'
            ]);
        } else {
            echo json_encode(['success' => false, 'message' => 'Invalid credentials']);
        }
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function logout() {
    echo json_encode(['success' => true, 'message' => 'Logged out successfully']);
}

// Statistics
function getStatistics($pdo) {
    try {
        $stats = [
            'members' => [
                'total' => $pdo->query("SELECT COUNT(*) FROM members")->fetchColumn(),
                'active' => $pdo->query("SELECT COUNT(*) FROM members WHERE status = 'active'")->fetchColumn(),
                'inactive' => $pdo->query("SELECT COUNT(*) FROM members WHERE status = 'inactive'")->fetchColumn()
            ],
            'complaints' => [
                'total' => $pdo->query("SELECT COUNT(*) FROM complaints")->fetchColumn(),
                'pending' => $pdo->query("SELECT COUNT(*) FROM complaints WHERE status = 'pending'")->fetchColumn(),
                'resolved' => $pdo->query("SELECT COUNT(*) FROM complaints WHERE status = 'resolved'")->fetchColumn(),
                'in_progress' => $pdo->query("SELECT COUNT(*) FROM complaints WHERE status = 'in_progress'")->fetchColumn()
            ],
            'messages' => [
                'total' => $pdo->query("SELECT COUNT(*) FROM messages")->fetchColumn(),
                'unread' => $pdo->query("SELECT COUNT(*) FROM messages WHERE status = 'unread'")->fetchColumn()
            ]
        ];
        
        echo json_encode(['success' => true, 'data' => $stats]);
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

// Messages CRUD
function getMessages($pdo) {
    try {
        $page = isset($_GET['page']) ? max(1, intval($_GET['page'])) : 1;
        $limit = isset($_GET['limit']) ? max(1, intval($_GET['limit'])) : 10;
        $offset = ($page - 1) * $limit;
        
        $stmt = $pdo->prepare("SELECT * FROM messages ORDER BY created_at DESC LIMIT ? OFFSET ?");
        $stmt->execute([$limit, $offset]);
        $messages = $stmt->fetchAll();
        
        $total = $pdo->query("SELECT COUNT(*) FROM messages")->fetchColumn();
        
        echo json_encode([
            'success' => true,
            'data' => [
                'data' => $messages,
                'pagination' => [
                    'current_page' => $page,
                    'per_page' => $limit,
                    'total' => $total,
                    'total_pages' => ceil($total / $limit)
                ]
            ]
        ]);
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function getMessageById($pdo, $id) {
    try {
        $stmt = $pdo->prepare("SELECT * FROM messages WHERE id = ?");
        $stmt->execute([$id]);
        $message = $stmt->fetch();
        
        if ($message) {
            echo json_encode(['success' => true, 'data' => $message]);
        } else {
            echo json_encode(['success' => false, 'message' => 'Message not found']);
        }
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function createMessage($pdo) {
    $input = json_decode(file_get_contents('php://input'), true);
    
    try {
        $stmt = $pdo->prepare("INSERT INTO messages (subject, content, type, status, created_at) VALUES (?, ?, ?, ?, NOW())");
        $stmt->execute([
            $input['subject'] ?? '',
            $input['content'] ?? '',
            $input['type'] ?? 'message',
            $input['status'] ?? 'unread'
        ]);
        
        $message_id = $pdo->lastInsertId();
        echo json_encode(['success' => true, 'data' => ['id' => $message_id], 'message' => 'Message created successfully']);
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function updateMessage($pdo, $id) {
    $input = json_decode(file_get_contents('php://input'), true);
    
    try {
        $stmt = $pdo->prepare("UPDATE messages SET subject = ?, content = ?, type = ?, status = ? WHERE id = ?");
        $stmt->execute([
            $input['subject'] ?? '',
            $input['content'] ?? '',
            $input['type'] ?? 'message',
            $input['status'] ?? 'unread',
            $id
        ]);
        
        echo json_encode(['success' => true, 'message' => 'Message updated successfully']);
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function deleteMessage($pdo, $id) {
    try {
        $stmt = $pdo->prepare("DELETE FROM messages WHERE id = ?");
        $stmt->execute([$id]);
        
        echo json_encode(['success' => true, 'message' => 'Message deleted successfully']);
    } catch (PDOException $e) {
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}
?>
