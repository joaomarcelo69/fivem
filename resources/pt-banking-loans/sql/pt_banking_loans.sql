-- Esquema de Base de Dados para Sistema de Empréstimos Portugueses

-- Tabela de Credit Scores
CREATE TABLE IF NOT EXISTS `pt_credit_scores` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `citizenid` VARCHAR(50) NOT NULL UNIQUE,
    `credit_score` INT DEFAULT 650,
    `last_update` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_citizenid` (`citizenid`)
);

-- Tabela de Histórico de Credit Score
CREATE TABLE IF NOT EXISTS `pt_credit_history` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `citizenid` VARCHAR(50) NOT NULL,
    `old_score` INT NOT NULL,
    `new_score` INT NOT NULL,
    `change_amount` INT NOT NULL,
    `reason` VARCHAR(255) NOT NULL,
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_citizenid` (`citizenid`),
    INDEX `idx_created` (`created_at`)
);

-- Tabela de Aplicações de Empréstimo
CREATE TABLE IF NOT EXISTS `pt_loan_applications` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `citizenid` VARCHAR(50) NOT NULL,
    `application_data` LONGTEXT NOT NULL,
    `status` ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    `processed_at` DATETIME NULL,
    INDEX `idx_citizenid` (`citizenid`),
    INDEX `idx_status` (`status`),
    INDEX `idx_created` (`created_at`)
);

-- Tabela de Empréstimos Ativos
CREATE TABLE IF NOT EXISTS `pt_loans` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `loan_id` VARCHAR(20) NOT NULL UNIQUE,
    `citizenid` VARCHAR(50) NOT NULL,
    `loan_data` LONGTEXT NOT NULL,
    `status` ENUM('active', 'paid_off', 'default') DEFAULT 'active',
    `next_payment_date` DATE NULL,
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_loan_id` (`loan_id`),
    INDEX `idx_citizenid` (`citizenid`),
    INDEX `idx_status` (`status`),
    INDEX `idx_payment_date` (`next_payment_date`)
);

-- Tabela de Transações de Empréstimos
CREATE TABLE IF NOT EXISTS `pt_loan_transactions` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `loan_id` VARCHAR(20) NOT NULL,
    `citizenid` VARCHAR(50) NOT NULL,
    `amount` DECIMAL(15,2) NOT NULL,
    `transaction_type` ENUM('payment', 'late_fee', 'early_repayment', 'disbursement') NOT NULL,
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_loan_id` (`loan_id`),
    INDEX `idx_citizenid` (`citizenid`),
    INDEX `idx_type` (`transaction_type`),
    INDEX `idx_created` (`created_at`)
);

-- Tabela de Contas Bancárias (se não existir do pt-advanced-economy)
CREATE TABLE IF NOT EXISTS `pt_bank_accounts` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `citizenid` VARCHAR(50) NOT NULL,
    `iban` VARCHAR(25) NOT NULL UNIQUE,
    `bank_name` VARCHAR(100) NOT NULL,
    `balance` DECIMAL(15,2) DEFAULT 0.00,
    `account_data` LONGTEXT,
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_citizenid` (`citizenid`),
    INDEX `idx_iban` (`iban`)
);

-- Tabela de Garantias e Colaterais
CREATE TABLE IF NOT EXISTS `pt_loan_collaterals` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `loan_id` VARCHAR(20) NOT NULL,
    `collateral_type` ENUM('property', 'vehicle', 'deposit', 'guarantor') NOT NULL,
    `collateral_data` LONGTEXT NOT NULL,
    `appraised_value` DECIMAL(15,2) NOT NULL,
    `status` ENUM('active', 'released', 'seized') DEFAULT 'active',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_loan_id` (`loan_id`),
    INDEX `idx_type` (`collateral_type`),
    INDEX `idx_status` (`status`)
);

-- Tabela de Contratos de Trabalho (se não existir do pt-advanced-economy)
CREATE TABLE IF NOT EXISTS `pt_job_contracts` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `citizenid` VARCHAR(50) NOT NULL,
    `contract_data` LONGTEXT NOT NULL,
    `status` ENUM('active', 'terminated', 'suspended') DEFAULT 'active',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    `terminated_at` DATETIME NULL,
    INDEX `idx_citizenid` (`citizenid`),
    INDEX `idx_status` (`status`)
);

-- Tabela de Notificações de Empréstimos
CREATE TABLE IF NOT EXISTS `pt_loan_notifications` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `citizenid` VARCHAR(50) NOT NULL,
    `loan_id` VARCHAR(20),
    `notification_type` VARCHAR(50) NOT NULL,
    `message` TEXT NOT NULL,
    `read_status` BOOLEAN DEFAULT FALSE,
    `scheduled_for` DATETIME NULL,
    `sent_at` DATETIME NULL,
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_citizenid` (`citizenid`),
    INDEX `idx_loan_id` (`loan_id`),
    INDEX `idx_scheduled` (`scheduled_for`),
    INDEX `idx_read` (`read_status`)
);

-- Inserir dados iniciais de exemplo
INSERT IGNORE INTO `pt_credit_scores` (`citizenid`, `credit_score`) VALUES
('ABC12345', 720),
('DEF67890', 650),
('GHI13579', 580);

-- Inserir transações de exemplo para histórico
INSERT INTO `pt_credit_history` (`citizenid`, `old_score`, `new_score`, `change_amount`, `reason`) VALUES
('ABC12345', 700, 720, 20, 'Pagamento em dia'),
('DEF67890', 630, 650, 20, 'Empréstimo aprovado'),
('GHI13579', 600, 580, -20, 'Pagamento em atraso');

-- Views úteis para relatórios
CREATE OR REPLACE VIEW `vw_loan_summary` AS
SELECT 
    l.citizenid,
    l.loan_id,
    JSON_UNQUOTE(JSON_EXTRACT(l.loan_data, '$.loan_type')) as loan_type,
    JSON_UNQUOTE(JSON_EXTRACT(l.loan_data, '$.bank_name')) as bank_name,
    CAST(JSON_UNQUOTE(JSON_EXTRACT(l.loan_data, '$.principal')) AS DECIMAL(15,2)) as principal,
    CAST(JSON_UNQUOTE(JSON_EXTRACT(l.loan_data, '$.remaining_balance')) AS DECIMAL(15,2)) as remaining_balance,
    CAST(JSON_UNQUOTE(JSON_EXTRACT(l.loan_data, '$.monthly_payment')) AS DECIMAL(15,2)) as monthly_payment,
    CAST(JSON_UNQUOTE(JSON_EXTRACT(l.loan_data, '$.interest_rate')) AS DECIMAL(5,4)) as interest_rate,
    l.status,
    l.next_payment_date,
    l.created_at
FROM pt_loans l;

CREATE OR REPLACE VIEW `vw_payment_schedule` AS
SELECT 
    l.citizenid,
    l.loan_id,
    l.next_payment_date,
    CAST(JSON_UNQUOTE(JSON_EXTRACT(l.loan_data, '$.monthly_payment')) AS DECIMAL(15,2)) as payment_amount,
    JSON_UNQUOTE(JSON_EXTRACT(l.loan_data, '$.bank_name')) as bank_name,
    DATEDIFF(l.next_payment_date, CURDATE()) as days_until_due
FROM pt_loans l 
WHERE l.status = 'active' 
AND l.next_payment_date IS NOT NULL;

-- Índices adicionais para performance
CREATE INDEX `idx_loan_data_type` ON `pt_loans` ((CAST(JSON_UNQUOTE(JSON_EXTRACT(loan_data, '$.loan_type')) AS CHAR(20))));
CREATE INDEX `idx_loan_data_bank` ON `pt_loans` ((CAST(JSON_UNQUOTE(JSON_EXTRACT(loan_data, '$.bank_code')) AS CHAR(10))));

-- Procedure para limpeza de dados antigos
DELIMITER ;;
CREATE PROCEDURE CleanOldLoanData()
BEGIN
    -- Limpar aplicações antigas rejeitadas (mais de 6 meses)
    DELETE FROM pt_loan_applications 
    WHERE status = 'rejected' 
    AND created_at < DATE_SUB(NOW(), INTERVAL 6 MONTH);
    
    -- Limpar histórico de credit score muito antigo (mais de 2 anos)
    DELETE FROM pt_credit_history 
    WHERE created_at < DATE_SUB(NOW(), INTERVAL 2 YEAR);
    
    -- Limpar notificações antigas lidas (mais de 3 meses)
    DELETE FROM pt_loan_notifications 
    WHERE read_status = TRUE 
    AND created_at < DATE_SUB(NOW(), INTERVAL 3 MONTH);
    
    SELECT 'Limpeza de dados antigos concluída' as message;
END;;
DELIMITER ;

-- Event scheduler para executar limpeza mensalmente (se suportado)
-- CREATE EVENT IF NOT EXISTS monthly_loan_cleanup
-- ON SCHEDULE EVERY 1 MONTH
-- DO CALL CleanOldLoanData();