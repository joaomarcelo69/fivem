-- Tabela para logs do anti-cheat
CREATE TABLE IF NOT EXISTS anticheat_logs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(128),
  steam_id VARCHAR(128),
  license VARCHAR(128),
  detection_type VARCHAR(64),
  value TEXT,
  timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;