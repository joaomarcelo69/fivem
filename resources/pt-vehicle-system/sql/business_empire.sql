-- 🇵🇹 Portuguese Business Empire Database Setup

-- Business ownership and management tables
CREATE TABLE IF NOT EXISTS `pt_owned_businesses` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `location_id` varchar(50) NOT NULL,
    `owner_citizenid` varchar(50) NOT NULL,
    `business_data` longtext NOT NULL,
    `purchase_date` datetime NOT NULL,
    `last_updated` timestamp DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `location_id` (`location_id`),
    KEY `owner_citizenid` (`owner_citizenid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Business employees table
CREATE TABLE IF NOT EXISTS `pt_business_employees` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `business_id` varchar(50) NOT NULL,
    `citizenid` varchar(50) NOT NULL,
    `position` varchar(50) NOT NULL,
    `salary` decimal(10,2) NOT NULL,
    `hire_date` datetime NOT NULL,
    `performance_rating` decimal(3,2) DEFAULT 75.00,
    `status` enum('active','inactive','fired') DEFAULT 'active',
    PRIMARY KEY (`id`),
    KEY `business_id` (`business_id`),
    KEY `citizenid` (`citizenid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Business vehicle inventory
CREATE TABLE IF NOT EXISTS `pt_business_inventory` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `business_id` varchar(50) NOT NULL,
    `vehicle_model` varchar(50) NOT NULL,
    `vehicle_name` varchar(100) NOT NULL,
    `cost_price` decimal(10,2) NOT NULL,
    `sale_price` decimal(10,2) DEFAULT NULL,
    `profit_margin` decimal(5,4) DEFAULT NULL,
    `status` enum('ordered','in_transit','available','sold','reserved') DEFAULT 'available',
    `condition` enum('new','used','damaged') DEFAULT 'new',
    `added_date` datetime NOT NULL,
    `sold_date` datetime DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `business_id` (`business_id`),
    KEY `status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Vehicle orders and logistics
CREATE TABLE IF NOT EXISTS `pt_vehicle_orders` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `order_id` varchar(100) NOT NULL,
    `business_id` varchar(50) NOT NULL,
    `order_details` longtext NOT NULL,
    `total_cost` decimal(12,2) NOT NULL,
    `status` enum('ordered','in_production','ready','in_transit','delivered','cancelled') DEFAULT 'ordered',
    `delivery_date` datetime DEFAULT NULL,
    `actual_delivery` datetime DEFAULT NULL,
    `transport_required` tinyint(1) DEFAULT 1,
    `logistics_company` varchar(100) DEFAULT NULL,
    `created_date` datetime NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `order_id` (`order_id`),
    KEY `business_id` (`business_id`),
    KEY `status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Logistics and delivery system
CREATE TABLE IF NOT EXISTS `pt_logistics_deliveries` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `job_id` varchar(100) NOT NULL,
    `driver_id` varchar(50) NOT NULL,
    `pickup_location` varchar(200) NOT NULL,
    `delivery_location` varchar(200) NOT NULL,
    `distance_km` decimal(6,2) NOT NULL,
    `vehicle_count` int(11) NOT NULL,
    `truck_type` varchar(50) NOT NULL,
    `payment` decimal(10,2) NOT NULL,
    `status` enum('available','assigned','in_progress','completed','failed') DEFAULT 'available',
    `assignment_time` datetime DEFAULT NULL,
    `completion_time` datetime DEFAULT NULL,
    `created_date` datetime NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `job_id` (`job_id`),
    KEY `driver_id` (`driver_id`),
    KEY `status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Business financial records
CREATE TABLE IF NOT EXISTS `pt_business_finances` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `business_id` varchar(50) NOT NULL,
    `transaction_type` enum('revenue','expense','tax','salary','maintenance') NOT NULL,
    `amount` decimal(12,2) NOT NULL,
    `description` varchar(500) NOT NULL,
    `transaction_date` datetime NOT NULL,
    `category` varchar(100) DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `business_id` (`business_id`),
    KEY `transaction_date` (`transaction_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Trucker registrations and licenses
CREATE TABLE IF NOT EXISTS `pt_trucker_licenses` (
    `citizenid` varchar(50) NOT NULL,
    `license_type` varchar(10) NOT NULL,
    `issue_date` datetime NOT NULL,
    `expiry_date` datetime NOT NULL,
    `experience_years` int(11) DEFAULT 0,
    `violations` int(11) DEFAULT 0,
    `status` enum('valid','suspended','expired') DEFAULT 'valid',
    PRIMARY KEY (`citizenid`, `license_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Business performance metrics
CREATE TABLE IF NOT EXISTS `pt_business_metrics` (
    `business_id` varchar(50) NOT NULL,
    `metric_date` date NOT NULL,
    `revenue` decimal(12,2) DEFAULT 0.00,
    `expenses` decimal(12,2) DEFAULT 0.00,
    `profit` decimal(12,2) DEFAULT 0.00,
    `vehicles_sold` int(11) DEFAULT 0,
    `vehicles_rented` int(11) DEFAULT 0,
    `customer_satisfaction` decimal(3,2) DEFAULT 0.00,
    `reputation_score` int(11) DEFAULT 50,
    PRIMARY KEY (`business_id`, `metric_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Insert default business locations
INSERT IGNORE INTO `pt_business_locations` (`location_id`, `name`, `type`, `location`, `coords`, `price`, `size`, `brand_rights`, `monthly_rent`, `reputation`) VALUES
('autoeuropa_lisboa', 'AutoEuropa Lisboa', 'dealership', 'Avenidas Novas, Lisboa', '{"x": -56.79, "y": -1096.58, "z": 26.42}', 750000.00, 'media', 'volkswagen,audi,skoda,seat', 8500.00, 85),
('renault_porto', 'Renault Porto', 'dealership', 'Cedofeita, Porto', '{"x": -1255.6, "y": -361.16, "z": 36.91}', 650000.00, 'media', 'renault,dacia,nissan', 7200.00, 78),
('toyota_coimbra', 'Toyota Coimbra', 'dealership', 'Solum, Coimbra', '{"x": 1204.5, "y": 2667.2, "z": 37.8}', 580000.00, 'pequena', 'toyota,lexus', 6500.00, 82),
('avis_aeroporto', 'Avis Aeroporto Lisboa', 'rental_company', 'Aeroporto Humberto Delgado', '{"x": -1037.5, "y": -2893.6, "z": 13.9}', 450000.00, 'pequena', 'avis', 5500.00, 90),
('hertz_oriente', 'Hertz Estação Oriente', 'rental_company', 'Parque das Nações, Lisboa', '{"x": -537.8, "y": -2225.2, "z": 6.4}', 420000.00, 'pequena', 'hertz', 5200.00, 88),
('logistica_norte', 'Centro Logístico do Norte', 'logistics_company', 'Zona Industrial, Maia', '{"x": -1800.0, "y": -1200.0, "z": 15.0}', 1500000.00, 'grande', 'scania,volvo,mercedes', 12000.00, 70),
('logistica_centro', 'Hub Logístico Centro', 'logistics_company', 'Zona Industrial, Coimbra', '{"x": -1900.0, "y": -1300.0, "z": 15.0}', 1200000.00, 'media', 'daf,iveco,man', 10000.00, 75),
('taxi_central_lisboa', 'Central de Táxis Lisboa', 'transport_company', 'Saldanha, Lisboa', '{"x": -234.5, "y": -867.2, "z": 30.5}', 950000.00, 'media', 'taxi', 9500.00, 82),
('taxi_porto', 'Rádio Táxis Porto', 'transport_company', 'Campanhã, Porto', '{"x": -1821.5, "y": -1207.3, "z": 13.0}', 800000.00, 'media', 'taxi', 8200.00, 79);

-- Insert wholesale vehicle pricing
INSERT IGNORE INTO `pt_wholesale_vehicles` (`model`, `brand`, `name`, `category`, `wholesale_price`, `retail_price`, `delivery_days`, `production_time`) VALUES
('blista', 'renault', 'Renault Clio', 'citadino', 11100.00, 18500.00, 2, 1),
('asea', 'volkswagen', 'VW Golf', 'compacto', 15000.00, 25000.00, 3, 2),
('premier', 'toyota', 'Toyota Corolla', 'sedan', 16800.00, 28000.00, 2, 1),
('washington', 'seat', 'SEAT Leon', 'compacto', 13200.00, 22000.00, 2, 1),
('oracle', 'bmw', 'BMW Série 3', 'executivo', 27000.00, 45000.00, 5, 3),
('cognoscenti', 'mercedes', 'Mercedes Classe E', 'executivo', 33000.00, 55000.00, 5, 3),
('dilettante', 'toyota', 'Toyota Prius', 'hibrido', 19200.00, 32000.00, 3, 2),
('rhapsody', 'dacia', 'Dacia Sandero', 'citadino', 9000.00, 15000.00, 1, 1),
('gresley', 'toyota', 'Toyota RAV4', 'suv', 22800.00, 38000.00, 4, 2),
('cavalcade', 'nissan', 'Nissan X-Trail', 'suv', 21000.00, 35000.00, 4, 2),
('schafter2', 'audi', 'Audi A4', 'executivo', 25200.00, 42000.00, 4, 2),
('fugitive', 'hyundai', 'Hyundai i30', 'compacto', 13800.00, 23000.00, 3, 1),
('minivan', 'renault', 'Renault Espace', 'monovolume', 24000.00, 40000.00, 4, 2),
('journey', 'peugeot', 'Peugeot 5008', 'monovolume', 22800.00, 38000.00, 4, 2),
('prairie', 'citroen', 'Citroen C3', 'citadino', 10200.00, 17000.00, 2, 1),
('stanier', 'opel', 'Opel Astra', 'compacto', 14400.00, 24000.00, 3, 1);

-- Insert logistics companies
INSERT IGNORE INTO `pt_logistics_companies` (`name`, `location`, `coords`, `specialty`, `fleet_size`, `reputation`, `truck_types`) VALUES
('Transportes Paulo Almeida', 'Aveiro', '{"x": -2000.0, "y": -1500.0, "z": 15.0}', 'Distribuição Automóvel', 25, 88, 'pequeno,medio,cegonha'),
('Rodoviária Nacional', 'Lisboa', '{"x": -1800.0, "y": -1200.0, "z": 15.0}', 'Transporte Nacional', 150, 92, 'pequeno,medio,grande'),
('Transportes J. Amaral', 'Porto', '{"x": -1900.0, "y": -1300.0, "z": 15.0}', 'Logística Industrial', 45, 85, 'medio,grande'),
('Luís Simões', 'Sintra', '{"x": -1750.0, "y": -1100.0, "z": 15.0}', 'Distribuição Nacional', 200, 95, 'pequeno,medio,grande,cegonha');

-- Create indexes for performance
CREATE INDEX idx_pt_owned_businesses_owner ON pt_owned_businesses(owner_citizenid);
CREATE INDEX idx_pt_business_employees_business ON pt_business_employees(business_id);
CREATE INDEX idx_pt_business_inventory_business ON pt_business_inventory(business_id, status);
CREATE INDEX idx_pt_vehicle_orders_status ON pt_vehicle_orders(status, delivery_date);
CREATE INDEX idx_pt_logistics_deliveries_status ON pt_logistics_deliveries(status, assignment_time);
CREATE INDEX idx_pt_business_finances_business_date ON pt_business_finances(business_id, transaction_date);
CREATE INDEX idx_pt_business_metrics_date ON pt_business_metrics(metric_date);