-- Esquema principal para o servidor RP Lusitano
-- Execute estas instruções na sua instância MySQL antes de iniciar o servidor.

CREATE TABLE IF NOT EXISTS `rp_players` (
    `identifier` VARCHAR(64) NOT NULL,
    `slot` TINYINT NOT NULL DEFAULT 1,
    `citizen_id` VARCHAR(16) NOT NULL,
    `firstname` VARCHAR(64) NULL,
    `lastname` VARCHAR(64) NULL,
    `job` VARCHAR(64) NOT NULL DEFAULT 'desempregado',
    `money` INT NOT NULL DEFAULT 0,
    `bank` INT NOT NULL DEFAULT 0,
    `status` LONGTEXT NULL,
    `inventory` LONGTEXT NULL,
    `last_position` LONGTEXT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`identifier`, `slot`),
    INDEX `idx_rp_players_identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `rp_ledger` (
    `id` TINYINT NOT NULL,
    `treasury` INT NOT NULL DEFAULT 0,
    `social_security` INT NOT NULL DEFAULT 0,
    `unemployment` INT NOT NULL DEFAULT 0,
    `municipal` INT NOT NULL DEFAULT 0,
    `bank_reserves` INT NOT NULL DEFAULT 0,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `rp_property_ownership` (
    `property_id` VARCHAR(64) NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `citizen_id` VARCHAR(16) NULL,
    `firstname` VARCHAR(64) NULL,
    `lastname` VARCHAR(64) NULL,
    `purchase_price` INT NOT NULL,
    `tax_due` DATE NULL,
    `storage` LONGTEXT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`property_id`),
    INDEX `idx_property_identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `rp_property_payments` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `property_id` VARCHAR(64) NOT NULL,
    `identifier` VARCHAR(64) NOT NULL,
    `amount` INT NOT NULL,
    `paid_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `rp_businesses` (
    `business_id` VARCHAR(64) NOT NULL,
    `label` VARCHAR(128) NULL,
    `balance` INT NOT NULL DEFAULT 0,
    `stock` LONGTEXT NULL,
    `ledger` LONGTEXT NULL,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`business_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `rp_business_transactions` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `business_id` VARCHAR(64) NOT NULL,
    `identifier` VARCHAR(64) NULL,
    `citizen_id` VARCHAR(16) NULL,
    `item` VARCHAR(64) NOT NULL,
    `quantity` INT NOT NULL,
    `unit_price` INT NOT NULL,
    `total` INT NOT NULL,
    `payment_method` VARCHAR(16) NOT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    INDEX `idx_business` (`business_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
