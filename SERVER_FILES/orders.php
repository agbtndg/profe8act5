<?php
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
header('Access-Control-Allow-Methods: GET, POST, PUT');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require 'db_connect.php';

$action = $_GET['action'] ?? '';

// Debug: Log all requests
$logEntry = date('Y-m-d H:i:s') . " | Action: $action | Method: " . $_SERVER['REQUEST_METHOD'];
error_log($logEntry);

// Read input data once at the beginning
$inputData = null;
$rawInput = '';

if (in_array($_SERVER['REQUEST_METHOD'], ['POST', 'PUT'])) {
    $rawInput = file_get_contents('php://input');
    error_log("Raw input received: " . $rawInput);
    if ($rawInput) {
        $inputData = json_decode($rawInput, true);
        error_log("Decoded input: " . json_encode($inputData));
    }
}

if ($action === 'getAll') {
    getAllOrders();
} elseif ($action === 'getById') {
    getOrderById($_GET['id'] ?? null);
} elseif ($action === 'getByBuyer') {
    getOrdersByBuyer($_GET['buyer_id'] ?? null);
} elseif ($action === 'getBySeller') {
    getOrdersBySeller($_GET['seller_id'] ?? null);
} elseif ($action === 'create') {
    createOrder($inputData);
} elseif ($action === 'updateStatus') {
    // Return debug info if not complete
    if (!$inputData || !isset($inputData['order_id']) || !isset($inputData['status'])) {
        http_response_code(400);
        echo json_encode([
            'success' => false,
            'message' => 'Order ID and status required',
            'debug' => [
                'REQUEST_METHOD' => $_SERVER['REQUEST_METHOD'],
                'rawInput' => $rawInput,
                'inputData' => $inputData,
                'hasOrderId' => isset($inputData['order_id']),
                'hasStatus' => isset($inputData['status']),
            ]
        ]);
        exit;
    }
    
    updateOrderStatus($inputData);
} else {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'Invalid action']);
}

function getAllOrders() {
    global $conn;
    
    try {
        $query = "SELECT 
                    o.id,
                    o.buyer_id,
                    o.total_amount,
                    o.status,
                    o.created_at,
                    o.updated_at,
                    u.email as buyer_email,
                    u.full_name as buyer_name
                  FROM orders o
                  LEFT JOIN users u ON o.buyer_id = u.id
                  ORDER BY o.created_at DESC";
        
        $result = $conn->query($query);
        
        if (!$result) {
            throw new Exception('Database error: ' . $conn->error);
        }
        
        $orders = [];
        while ($row = $result->fetch_assoc()) {
            $orderId = $row['id'];
            
            // Get items for this order
            $itemQuery = "SELECT 
                            oi.id,
                            oi.order_id,
                            oi.product_id,
                            oi.seller_id,
                            oi.product_name,
                            oi.quantity,
                            oi.price_per_unit,
                            p.image_url as image
                          FROM order_items oi
                          LEFT JOIN products p ON oi.product_id = p.id
                          WHERE oi.order_id = ?
                          AND oi.product_id IS NOT NULL";
            
            $itemStmt = $conn->prepare($itemQuery);
            $itemStmt->bind_param('i', $orderId);
            $itemStmt->execute();
            $itemResult = $itemStmt->get_result();
            
            $items = [];
            while ($itemRow = $itemResult->fetch_assoc()) {
                $items[] = [
                    'id' => (int)$itemRow['id'],
                    'order_id' => (int)$itemRow['order_id'],
                    'product_id' => (int)$itemRow['product_id'],
                    'seller_id' => (int)$itemRow['seller_id'],
                    'product_name' => $itemRow['product_name'],
                    'quantity' => (int)$itemRow['quantity'],
                    'price_per_unit' => (float)$itemRow['price_per_unit'],
                    'image' => $itemRow['image']
                ];
            }
            
            $orders[] = [
                'id' => (int)$row['id'],
                'buyer_id' => (int)$row['buyer_id'],
                'buyer_email' => $row['buyer_email'],
                'buyer_name' => $row['buyer_name'],
                'total_amount' => (float)$row['total_amount'],
                'status' => $row['status'],
                'created_at' => $row['created_at'],
                'updated_at' => $row['updated_at'],
                'items' => $items
            ];
        }
        
        echo json_encode(['success' => true, 'data' => $orders]);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function getOrderById($orderId) {
    global $conn;
    
    if (!$orderId) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Order ID required']);
        return;
    }
    
    try {
        $query = "SELECT 
                    o.id,
                    o.buyer_id,
                    o.total_amount,
                    o.status,
                    o.created_at,
                    o.updated_at,
                    u.email as buyer_email,
                    u.full_name as buyer_name
                  FROM orders o
                  LEFT JOIN users u ON o.buyer_id = u.id
                  WHERE o.id = ?";
        
        $stmt = $conn->prepare($query);
        $stmt->bind_param('i', $orderId);
        $stmt->execute();
        $result = $stmt->get_result();
        
        if ($result->num_rows === 0) {
            http_response_code(404);
            echo json_encode(['success' => false, 'message' => 'Order not found']);
            return;
        }
        
        $row = $result->fetch_assoc();
        
        // Get items for this order
        $itemQuery = "SELECT 
                        oi.id,
                        oi.order_id,
                        oi.product_id,
                        oi.seller_id,
                        oi.product_name,
                        oi.quantity,
                        oi.price_per_unit,
                        p.image_url as image
                      FROM order_items oi
                      LEFT JOIN products p ON oi.product_id = p.id
                      WHERE oi.order_id = ?
                      AND oi.product_id IS NOT NULL";
        
        $itemStmt = $conn->prepare($itemQuery);
        $itemStmt->bind_param('i', $orderId);
        $itemStmt->execute();
        $itemResult = $itemStmt->get_result();
        
        $items = [];
        while ($itemRow = $itemResult->fetch_assoc()) {
            $items[] = [
                'id' => (int)$itemRow['id'],
                'order_id' => (int)$itemRow['order_id'],
                'product_id' => (int)$itemRow['product_id'],
                'seller_id' => (int)$itemRow['seller_id'],
                'product_name' => $itemRow['product_name'],
                'quantity' => (int)$itemRow['quantity'],
                'price_per_unit' => (float)$itemRow['price_per_unit'],
                'image' => $itemRow['image']
            ];
        }
        
        $order = [
            'id' => (int)$row['id'],
            'buyer_id' => (int)$row['buyer_id'],
            'buyer_email' => $row['buyer_email'],
            'buyer_name' => $row['buyer_name'],
            'total_amount' => (float)$row['total_amount'],
            'status' => $row['status'],
            'created_at' => $row['created_at'],
            'updated_at' => $row['updated_at'],
            'items' => $items
        ];
        
        echo json_encode(['success' => true, 'data' => $order]);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function createOrder($data) {
    global $conn;
    
    if (!$data || !isset($data['buyer_id']) || !isset($data['items']) || !isset($data['total_amount'])) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Missing required fields']);
        return;
    }
    
    try {
        $conn->begin_transaction();
        
        // Get seller_id from the first item (or from data if provided)
        $sellerId = $data['seller_id'] ?? ($data['items'][0]['seller_id'] ?? null);
        
        if (!$sellerId) {
            http_response_code(400);
            echo json_encode(['success' => false, 'message' => 'Seller ID is required']);
            return;
        }
        
        // Generate unique order number
        $orderNumber = 'ORD-' . date('Ymd') . '-' . strtoupper(bin2hex(random_bytes(3)));
        
        // Create order with seller_id and order_number
        $query = "INSERT INTO orders (buyer_id, seller_id, order_number, total_amount, status) VALUES (?, ?, ?, ?, 'pending')";
        $stmt = $conn->prepare($query);
        $stmt->bind_param('iiss', $data['buyer_id'], $sellerId, $orderNumber, $data['total_amount']);
        $stmt->execute();
        $orderId = $conn->insert_id;
        
        // Add order items
        $itemQuery = "INSERT INTO order_items (order_id, product_id, seller_id, product_name, quantity, price_per_unit) 
                      VALUES (?, ?, ?, ?, ?, ?)";
        $itemStmt = $conn->prepare($itemQuery);
        
        foreach ($data['items'] as $item) {
            $itemStmt->bind_param(
                'iiisid',
                $orderId,
                $item['product_id'],
                $item['seller_id'],
                $item['product_name'],
                $item['quantity'],
                $item['price_per_unit']
            );
            $itemStmt->execute();
            
            // Update product stock
            $updateStockQuery = "UPDATE products SET stock_quantity = stock_quantity - ? WHERE id = ?";
            $stockStmt = $conn->prepare($updateStockQuery);
            $stockStmt->bind_param('ii', $item['quantity'], $item['product_id']);
            $stockStmt->execute();
        }
        
        $conn->commit();
        
        echo json_encode(['success' => true, 'message' => 'Order created', 'order_id' => $orderId, 'order_number' => $orderNumber]);
    } catch (Exception $e) {
        $conn->rollback();
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function updateOrderStatus($data) {
    global $conn;
    
    if (!$data || !isset($data['order_id']) || !isset($data['status'])) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Order ID and status required']);
        return;
    }
    
    $orderId = $data['order_id'];
    $status = $data['status'];
    
    try {
        $query = "UPDATE orders SET status = ?, updated_at = NOW() WHERE id = ?";
        $stmt = $conn->prepare($query);
        $stmt->bind_param('si', $status, $orderId);
        $stmt->execute();
        
        if ($stmt->affected_rows === 0) {
            http_response_code(404);
            echo json_encode(['success' => false, 'message' => 'Order not found']);
            return;
        }
        
        echo json_encode(['success' => true, 'message' => 'Order status updated']);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function getOrdersByBuyer($buyerId) {
    global $conn;
    
    if (!$buyerId) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Buyer ID required']);
        return;
    }
    
    try {
        $query = "SELECT 
                    o.id,
                    o.buyer_id,
                    o.seller_id,
                    o.order_number,
                    o.total_amount,
                    o.status,
                    o.created_at,
                    o.updated_at
                  FROM orders o
                  WHERE o.buyer_id = ?
                  ORDER BY o.created_at DESC";
        
        $stmt = $conn->prepare($query);
        $stmt->bind_param('i', $buyerId);
        $stmt->execute();
        $result = $stmt->get_result();
        
        $orders = [];
        while ($row = $result->fetch_assoc()) {
            $orderId = $row['id'];
            
            // Get items for this order
            $itemQuery = "SELECT 
                            oi.id,
                            oi.order_id,
                            oi.product_id,
                            oi.seller_id,
                            oi.product_name,
                            oi.quantity,
                            oi.price_per_unit,
                            p.image_url as image
                          FROM order_items oi
                          LEFT JOIN products p ON oi.product_id = p.id
                          WHERE oi.order_id = ?
                          AND oi.product_id IS NOT NULL";
            
            $itemStmt = $conn->prepare($itemQuery);
            $itemStmt->bind_param('i', $orderId);
            $itemStmt->execute();
            $itemResult = $itemStmt->get_result();
            
            $items = [];
            while ($itemRow = $itemResult->fetch_assoc()) {
                $items[] = [
                    'id' => (int)$itemRow['id'],
                    'order_id' => (int)$itemRow['order_id'],
                    'product_id' => (int)$itemRow['product_id'],
                    'seller_id' => (int)$itemRow['seller_id'],
                    'product_name' => $itemRow['product_name'],
                    'quantity' => (int)$itemRow['quantity'],
                    'price_per_unit' => (float)$itemRow['price_per_unit'],
                    'image' => $itemRow['image']
                ];
            }
            
            $orders[] = [
                'id' => (int)$row['id'],
                'buyer_id' => (int)$row['buyer_id'],
                'seller_id' => (int)$row['seller_id'],
                'order_number' => $row['order_number'],
                'total_amount' => (float)$row['total_amount'],
                'status' => $row['status'],
                'created_at' => $row['created_at'],
                'updated_at' => $row['updated_at'],
                'items' => $items
            ];
        }
        
        echo json_encode(['success' => true, 'data' => $orders]);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}

function getOrdersBySeller($sellerId) {
    global $conn;
    
    if (!$sellerId) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Seller ID required']);
        return;
    }
    
    try {
        $query = "SELECT 
                    o.id,
                    o.buyer_id,
                    o.seller_id,
                    o.order_number,
                    o.total_amount,
                    o.status,
                    o.created_at,
                    o.updated_at,
                    u.email as buyer_email,
                    u.full_name as buyer_name
                  FROM orders o
                  LEFT JOIN users u ON o.buyer_id = u.id
                  WHERE o.seller_id = ?
                  ORDER BY o.created_at DESC";
        
        $stmt = $conn->prepare($query);
        $stmt->bind_param('i', $sellerId);
        $stmt->execute();
        $result = $stmt->get_result();
        
        $orders = [];
        while ($row = $result->fetch_assoc()) {
            $orderId = $row['id'];
            
            // Get items for this order
            $itemQuery = "SELECT 
                            oi.id,
                            oi.order_id,
                            oi.product_id,
                            oi.seller_id,
                            oi.product_name,
                            oi.quantity,
                            oi.price_per_unit,
                            p.image_url as image
                          FROM order_items oi
                          LEFT JOIN products p ON oi.product_id = p.id
                          WHERE oi.order_id = ?
                          AND oi.product_id IS NOT NULL";
            
            $itemStmt = $conn->prepare($itemQuery);
            $itemStmt->bind_param('i', $orderId);
            $itemStmt->execute();
            $itemResult = $itemStmt->get_result();
            
            $items = [];
            while ($itemRow = $itemResult->fetch_assoc()) {
                $items[] = [
                    'id' => (int)$itemRow['id'],
                    'order_id' => (int)$itemRow['order_id'],
                    'product_id' => (int)$itemRow['product_id'],
                    'seller_id' => (int)$itemRow['seller_id'],
                    'product_name' => $itemRow['product_name'],
                    'quantity' => (int)$itemRow['quantity'],
                    'price_per_unit' => (float)$itemRow['price_per_unit'],
                    'image' => $itemRow['image']
                ];
            }
            
            $orders[] = [
                'id' => (int)$row['id'],
                'buyer_id' => (int)$row['buyer_id'],
                'seller_id' => (int)$row['seller_id'],
                'buyer_email' => $row['buyer_email'],
                'buyer_name' => $row['buyer_name'],
                'order_number' => $row['order_number'],
                'total_amount' => (float)$row['total_amount'],
                'status' => $row['status'],
                'created_at' => $row['created_at'],
                'updated_at' => $row['updated_at'],
                'items' => $items
            ];
        }
        
        echo json_encode(['success' => true, 'data' => $orders]);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => $e->getMessage()]);
    }
}
?>
