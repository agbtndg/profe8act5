-- Fix orders table status enum to match app statuses
ALTER TABLE `orders` 
MODIFY `status` enum('pending','processing','shipped','delivered','cancelled') DEFAULT 'pending';

-- Optional: If you want to update existing orders from old status values
-- UPDATE orders SET status = 'pending' WHERE status = 'pending';
-- UPDATE orders SET status = 'cancelled' WHERE status = 'cancelled';
