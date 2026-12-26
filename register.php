<?php
require_once __DIR__ . '/includes/bootstrap.php';
require_once __DIR__ . '/includes/uploads.php';
require_once __DIR__ . '/includes/firebase.php';
header('Content-Type: application/json');

// Include database connection
require_once 'db.php';

// Handle POST request
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    try {
        if (!checkRateLimit('register ' . $_SERVER['REMOTE_ADDR'], 10, 3600)) {
            denyRequest(429, 'Too many attempts. Please try again later.');
        }
        // Get form data
        $email = isset($_POST['email']) ? trim($_POST['email']) : '';
        $password = isset($_POST['password']) ? trim($_POST['password']) : '';
        $nidNumber = isset($_POST['nid_number']) ? trim($_POST['nid_number']) : '';
        $nidFront = isset($_FILES['nid_front']) ? $_FILES['nid_front'] : null;
        $nidBack = isset($_FILES['nid_back']) ? $_FILES['nid_back'] : null;
        // The Firebase account only counts if its signed token says so
        $claims = verifyFirebaseToken((string)($_POST['id_token'] ?? ''), config('FIREBASE_PROJECT_ID', 'space-21c7e'), firebaseCertificates());
        $firebaseUid = $claims && strcasecmp($claims['email'] ?? '', $email) === 0 ? $claims['sub'] : '';

        // Basic validation
        if (empty($email) || empty($password) || empty($nidNumber)) {
            echo json_encode([
                'success' => false,
                'message' => 'All fields are required.'
            ]);
            exit;
        }

        // Validate email
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            echo json_encode([
                'success' => false,
                'message' => 'Invalid email format.'
            ]);
            exit;
        }

        // Validate NID number format (assuming 10 or 13 digits)
        if (!preg_match('/^\d{10}$|^\d{13}$/', $nidNumber)) {
            echo json_encode([
                'success' => false,
                'message' => 'NID number must be 10 or 13 digits.'
            ]);
            exit;
        }

        // Validate password strength (min 8 chars + at least 1 digit)
        $pwErrors = validatePassword($password);
        if (!empty($pwErrors)) {
            echo json_encode([
                'success' => false,
                'message' => implode(' ', $pwErrors)
            ]);
            exit;
        }

        // Validate NID photos
        if (!$nidFront || !$nidBack) {
            echo json_encode([
                'success' => false,
                'message' => 'Both NID photos are required.'
            ]);
            exit;
        }

        // Check if email already exists
        $stmt = $conn->prepare('SELECT id FROM users WHERE email = ?');
        $stmt->bind_param('s', $email);
        $stmt->execute();
        $result = $stmt->get_result();
        if ($result->num_rows > 0) {
            echo json_encode([
                'success' => false,
                'message' => 'Email already registered.'
            ]);
            exit;
        }

        // Check if NID number already exists
        $stmt = $conn->prepare('SELECT id FROM users WHERE nid_number = ?');
        $stmt->bind_param('s', $nidNumber);
        $stmt->execute();
        $result = $stmt->get_result();
        if ($result->num_rows > 0) {
            echo json_encode([
                'success' => false,
                'message' => 'NID number already registered.'
            ]);
            exit;
        }

        // Check if Firebase UID already exists (if provided)
        if (!empty($firebaseUid)) {
            $stmt = $conn->prepare('SELECT id FROM users WHERE firebase_uid = ?');
            $stmt->bind_param('s', $firebaseUid);
            $stmt->execute();
            $result = $stmt->get_result();
            if ($result->num_rows > 0) {
                echo json_encode([
                    'success' => false,
                    'message' => 'Firebase account already registered.'
                ]);
                exit;
            }
        }

        // Store the NID photos
        $frontPath = $backPath = '';
        try {
            $frontPath = storeUpload($nidFront, 'nid', ['image'])['path'];
            $backPath = storeUpload($nidBack, 'nid', ['image'])['path'];
        } catch (RuntimeException $e) {
            if ($frontPath) {
                unlink($frontPath);
            }
            denyRequest(400, $e->getMessage());
        }

        // Hash password
        $hashedPassword = password_hash($password, PASSWORD_DEFAULT);

        // Insert user into database (including Firebase UID if provided)
        if (!empty($firebaseUid)) {
            $stmt = $conn->prepare('INSERT INTO users (email, password, nid_number, nid_front_photo, nid_back_photo, verification_status, firebase_uid, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, NOW())');
            $verificationStatus = 'pending';
            $stmt->bind_param('sssssss', $email, $hashedPassword, $nidNumber, $frontPath, $backPath, $verificationStatus, $firebaseUid);
        } else {
            $stmt = $conn->prepare('INSERT INTO users (email, password, nid_number, nid_front_photo, nid_back_photo, verification_status, created_at) VALUES (?, ?, ?, ?, ?, ?, NOW())');
            $verificationStatus = 'pending';
            $stmt->bind_param('ssssss', $email, $hashedPassword, $nidNumber, $frontPath, $backPath, $verificationStatus);
        }

        if ($stmt->execute()) {
            echo json_encode([
                'success' => true,
                'message' => 'Registration successful! Your account is pending verification. You will be notified once your NID is verified.',
                'user_id' => $conn->insert_id
            ]);
        } else {
            // Clean up uploaded files if database insert fails
            if (file_exists($frontPath)) {
                unlink($frontPath);
            }
            if (file_exists($backPath)) {
                unlink($backPath);
            }
            echo json_encode([
                'success' => false,
                'message' => 'Registration failed. Please try again.'
            ]);
        }

    } catch (Exception $e) {
        // Log actual error but don't expose it
        error_log('Registration error: ' . $e->getMessage());
        http_response_code(500);
        echo json_encode([
            'success' => false,
            'message' => 'Registration failed due to a server error. Please try again.'
        ]);
    }
} else {
    echo json_encode([
        'success' => false,
        'message' => 'Invalid request method.'
    ]);
}
?>
