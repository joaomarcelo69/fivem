-- Esquema de Base de Dados para Sistema de IA Administrativo

-- Tabela de Sessões de Suporte
CREATE TABLE IF NOT EXISTS `pt_admin_ai_sessions` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `session_id` VARCHAR(50) NOT NULL UNIQUE,
    `citizenid` VARCHAR(50) NOT NULL,
    `request_data` LONGTEXT NOT NULL,
    `status` ENUM('analyzing', 'resolving', 'resolved', 'escalated', 'information_provided') DEFAULT 'analyzing',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_session_id` (`session_id`),
    INDEX `idx_citizenid` (`citizenid`),
    INDEX `idx_status` (`status`),
    INDEX `idx_created` (`created_at`)
);

-- Tabela de Dados de Aprendizagem da IA
CREATE TABLE IF NOT EXISTS `pt_admin_ai_learning` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `problem_type` VARCHAR(50) NOT NULL,
    `learning_data` LONGTEXT NOT NULL,
    `success_rate` DECIMAL(5,4) DEFAULT 0.0000,
    `total_attempts` INT DEFAULT 0,
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY `unique_problem_type` (`problem_type`),
    INDEX `idx_problem_type` (`problem_type`),
    INDEX `idx_success_rate` (`success_rate`)
);

-- Tabela de Flags e Detecções Automáticas
CREATE TABLE IF NOT EXISTS `pt_admin_ai_flags` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `citizenid` VARCHAR(50) NOT NULL,
    `flag_type` VARCHAR(50) NOT NULL,
    `flag_data` LONGTEXT NOT NULL,
    `confidence` DECIMAL(3,2) DEFAULT 0.00,
    `investigated` BOOLEAN DEFAULT FALSE,
    `investigator_id` VARCHAR(50) NULL,
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    `investigated_at` DATETIME NULL,
    INDEX `idx_citizenid` (`citizenid`),
    INDEX `idx_flag_type` (`flag_type`),
    INDEX `idx_confidence` (`confidence`),
    INDEX `idx_investigated` (`investigated`),
    INDEX `idx_created` (`created_at`)
);

-- Tabela de Logs de Ações da IA
CREATE TABLE IF NOT EXISTS `pt_admin_ai_logs` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `citizenid` VARCHAR(50) NOT NULL,
    `action_type` VARCHAR(50) NOT NULL,
    `description` TEXT NOT NULL,
    `success` BOOLEAN DEFAULT TRUE,
    `error_message` TEXT NULL,
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_citizenid` (`citizenid`),
    INDEX `idx_action_type` (`action_type`),
    INDEX `idx_success` (`success`),
    INDEX `idx_created` (`created_at`)
);

-- Tabela de Estatísticas da IA
CREATE TABLE IF NOT EXISTS `pt_admin_ai_statistics` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `metric_name` VARCHAR(50) NOT NULL,
    `metric_value` BIGINT NOT NULL,
    `metric_date` DATE NOT NULL,
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY `unique_metric_date` (`metric_name`, `metric_date`),
    INDEX `idx_metric_name` (`metric_name`),
    INDEX `idx_metric_date` (`metric_date`)
);

-- Tabela de Configurações Dinâmicas da IA
CREATE TABLE IF NOT EXISTS `pt_admin_ai_config` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `config_key` VARCHAR(100) NOT NULL UNIQUE,
    `config_value` TEXT NOT NULL,
    `config_type` ENUM('string', 'number', 'boolean', 'json') DEFAULT 'string',
    `description` TEXT NULL,
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_config_key` (`config_key`)
);

-- Tabela de Feedback dos Utilizadores
CREATE TABLE IF NOT EXISTS `pt_admin_ai_feedback` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `session_id` VARCHAR(50) NOT NULL,
    `citizenid` VARCHAR(50) NOT NULL,
    `rating` TINYINT CHECK (rating >= 1 AND rating <= 5),
    `feedback_text` TEXT NULL,
    `helpful` BOOLEAN NULL,
    `resolved` BOOLEAN NULL,
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_session_id` (`session_id`),
    INDEX `idx_citizenid` (`citizenid`),
    INDEX `idx_rating` (`rating`),
    INDEX `idx_created` (`created_at`)
);

-- Tabela de Blacklist/Limitação de Uso
CREATE TABLE IF NOT EXISTS `pt_admin_ai_limits` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `citizenid` VARCHAR(50) NOT NULL,
    `limit_type` ENUM('daily_exceeded', 'spam_detection', 'abuse', 'temporary_ban') NOT NULL,
    `limit_reason` TEXT NOT NULL,
    `expires_at` DATETIME NULL,
    `created_by` VARCHAR(50) NULL, -- admin que aplicou
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_citizenid` (`citizenid`),
    INDEX `idx_limit_type` (`limit_type`),
    INDEX `idx_expires` (`expires_at`)
);

-- Inserir dados iniciais de configuração
INSERT IGNORE INTO `pt_admin_ai_config` (`config_key`, `config_value`, `config_type`, `description`) VALUES
('auto_resolve_enabled', 'true', 'boolean', 'Permitir resolução automática de problemas'),
('learning_enabled', 'true', 'boolean', 'Permitir aprendizagem automática'),
('max_daily_interactions', '50', 'number', 'Máximo de interações diárias por jogador'),
('confidence_threshold', '0.8', 'number', 'Threshold de confiança para auto-resolução'),
('escalation_threshold', '0.6', 'number', 'Threshold para escalação'),
('response_delay_min', '2', 'number', 'Delay mínimo de resposta em segundos'),
('response_delay_max', '5', 'number', 'Delay máximo de resposta em segundos'),
('discord_webhook_url', '', 'string', 'URL do webhook Discord para notificações'),
('maintenance_mode', 'false', 'boolean', 'Modo de manutenção da IA');

-- Inserir dados de aprendizagem iniciais
INSERT IGNORE INTO `pt_admin_ai_learning` (`problem_type`, `learning_data`, `success_rate`, `total_attempts`) VALUES
('stuck', '{"effective_solutions": {"teleport_safe": 15, "respawn_character": 8, "reset_position": 12}, "common_locations": ["airport", "hospital", "bank"], "success_factors": ["position_unchanged", "no_vehicle", "duration_over_60s"]}', 0.8500, 35),
('vehicle', '{"effective_solutions": {"respawn_vehicle": 20, "check_garage": 15, "insurance_claim": 5}, "common_issues": ["despawn", "stuck_vehicle", "no_keys"], "success_factors": ["player_owned", "valid_spawn_location"]}', 0.7200, 40),
('inventory', '{"effective_solutions": {"refresh_inventory": 25, "relog_suggestion": 18, "item_recovery": 7}, "common_causes": ["desync", "overweight", "item_duplication"], "success_factors": ["valid_items", "weight_check"]}', 0.9000, 50),
('money', '{"effective_solutions": {"refresh_hud": 30, "check_bank": 12, "transaction_verify": 8}, "common_issues": ["display_bug", "sync_issue", "transaction_delay"], "success_factors": ["valid_balance", "recent_transaction"]}', 0.8800, 50),
('job', '{"effective_solutions": {"restart_job": 22, "check_requirements": 15, "reset_job_data": 8}, "common_problems": ["duty_status", "location_issue", "requirement_not_met"], "success_factors": ["valid_job", "correct_location"]}', 0.7500, 45);

-- Inserir estatísticas iniciais
INSERT IGNORE INTO `pt_admin_ai_statistics` (`metric_name`, `metric_value`, `metric_date`) VALUES
('total_interactions', 0, CURDATE()),
('problems_resolved', 0, CURDATE()),
('escalations', 0, CURDATE()),
('false_positives', 0, CURDATE()),
('average_response_time', 0, CURDATE()),
('player_satisfaction', 0, CURDATE());

-- Views úteis para análise
CREATE OR REPLACE VIEW `vw_ai_performance_summary` AS
SELECT 
    DATE(created_at) as date,
    COUNT(*) as total_sessions,
    SUM(CASE WHEN status = 'resolved' THEN 1 ELSE 0 END) as resolved_count,
    SUM(CASE WHEN status = 'escalated' THEN 1 ELSE 0 END) as escalated_count,
    ROUND(SUM(CASE WHEN status = 'resolved' THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) as resolution_rate
FROM pt_admin_ai_sessions 
WHERE created_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
GROUP BY DATE(created_at)
ORDER BY date DESC;

CREATE OR REPLACE VIEW `vw_problem_type_analysis` AS
SELECT 
    JSON_UNQUOTE(JSON_EXTRACT(request_data, '$.problem_type')) as problem_type,
    COUNT(*) as total_requests,
    SUM(CASE WHEN status = 'resolved' THEN 1 ELSE 0 END) as resolved_requests,
    ROUND(SUM(CASE WHEN status = 'resolved' THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) as success_rate,
    AVG(TIMESTAMPDIFF(SECOND, created_at, updated_at)) as avg_resolution_time
FROM pt_admin_ai_sessions 
WHERE JSON_UNQUOTE(JSON_EXTRACT(request_data, '$.problem_type')) IS NOT NULL
GROUP BY JSON_UNQUOTE(JSON_EXTRACT(request_data, '$.problem_type'))
ORDER BY total_requests DESC;

CREATE OR REPLACE VIEW `vw_ai_flags_summary` AS
SELECT 
    flag_type,
    COUNT(*) as total_flags,
    SUM(CASE WHEN investigated = TRUE THEN 1 ELSE 0 END) as investigated_flags,
    AVG(confidence) as avg_confidence,
    COUNT(CASE WHEN confidence > 0.9 THEN 1 END) as high_confidence_flags
FROM pt_admin_ai_flags 
WHERE created_at >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
GROUP BY flag_type
ORDER BY total_flags DESC;

-- Índices adicionais para performance
CREATE INDEX `idx_session_problem_type` ON `pt_admin_ai_sessions` ((CAST(JSON_UNQUOTE(JSON_EXTRACT(request_data, '$.problem_type')) AS CHAR(50))));
CREATE INDEX `idx_session_severity` ON `pt_admin_ai_sessions` ((CAST(JSON_UNQUOTE(JSON_EXTRACT(request_data, '$.severity')) AS CHAR(20))));

-- Trigger para atualizar estatísticas automaticamente
DELIMITER ;;
CREATE TRIGGER `update_ai_statistics` 
AFTER UPDATE ON `pt_admin_ai_sessions`
FOR EACH ROW
BEGIN
    IF NEW.status = 'resolved' AND OLD.status != 'resolved' THEN
        INSERT INTO pt_admin_ai_statistics (metric_name, metric_value, metric_date)
        VALUES ('problems_resolved', 1, CURDATE())
        ON DUPLICATE KEY UPDATE metric_value = metric_value + 1;
    END IF;
    
    IF NEW.status = 'escalated' AND OLD.status != 'escalated' THEN
        INSERT INTO pt_admin_ai_statistics (metric_name, metric_value, metric_date)
        VALUES ('escalations', 1, CURDATE())
        ON DUPLICATE KEY UPDATE metric_value = metric_value + 1;
    END IF;
END;;
DELIMITER ;

-- Procedure para limpeza automática
DELIMITER ;;
CREATE PROCEDURE CleanOldAIData()
BEGIN
    -- Limpar sessões antigas resolvidas (mais de 30 dias)
    DELETE FROM pt_admin_ai_sessions 
    WHERE status = 'resolved' 
    AND created_at < DATE_SUB(NOW(), INTERVAL 30 DAY);
    
    -- Limpar logs antigos (mais de 60 dias)
    DELETE FROM pt_admin_ai_logs 
    WHERE created_at < DATE_SUB(NOW(), INTERVAL 60 DAY);
    
    -- Limpar flags antigas investigadas (mais de 14 dias)
    DELETE FROM pt_admin_ai_flags 
    WHERE investigated = TRUE 
    AND investigated_at < DATE_SUB(NOW(), INTERVAL 14 DAY);
    
    -- Limpar estatísticas antigas (mais de 90 dias)
    DELETE FROM pt_admin_ai_statistics 
    WHERE metric_date < DATE_SUB(CURDATE(), INTERVAL 90 DAY);
    
    SELECT 'Limpeza automática de dados IA concluída' as message;
END;;
DELIMITER ;

-- Event scheduler para limpeza semanal
-- CREATE EVENT IF NOT EXISTS weekly_ai_cleanup
-- ON SCHEDULE EVERY 1 WEEK
-- DO CALL CleanOldAIData();