-- Database Optimization for FiveM Server
-- Adds indexes and optimizes tables for better performance

-- Optimize players table
ALTER TABLE players ADD INDEX idx_license (license);
ALTER TABLE players ADD INDEX idx_citizenid (citizenid);
ALTER TABLE players ADD INDEX idx_steam (steam);

-- Optimize vehicles table
ALTER TABLE vehicles ADD INDEX idx_plate (plate);
ALTER TABLE vehicles ADD INDEX idx_citizenid (citizenid);
ALTER TABLE vehicles ADD INDEX idx_model (model);

-- Optimize inventory tables
ALTER TABLE inventories ADD INDEX idx_identifier (identifier);
ALTER TABLE inventory_items ADD INDEX idx_inventory_id (inventory_id);
ALTER TABLE inventory_items ADD INDEX idx_name (name);

-- Optimize performance sensitive tables
ALTER TABLE fines ADD INDEX idx_citizenid (citizenid);
ALTER TABLE fines ADD INDEX idx_created_at (created_at);

-- Clean up old data (older than 30 days)
DELETE FROM fines WHERE created_at < DATE_SUB(NOW(), INTERVAL 30 DAY);

-- Optimize tables
OPTIMIZE TABLE players, vehicles, inventories, inventory_items, fines;

-- Show table status
SELECT 
    table_name,
    table_rows,
    ROUND(((data_length + index_length) / 1024 / 1024), 2) AS 'Size (MB)'
FROM information_schema.tables 
WHERE table_schema = DATABASE()
ORDER BY (data_length + index_length) DESC;
