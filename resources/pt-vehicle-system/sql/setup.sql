-- 🇵🇹 Portuguese Vehicle System - Database Setup

CREATE TABLE IF NOT EXISTS `pt_vehicle_purchases` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `citizenid` varchar(50) NOT NULL,
    `vehicle_name` varchar(100) NOT NULL,
    `plate` varchar(10) NOT NULL,
    `price` decimal(10,2) NOT NULL,
    `dealership` varchar(100) NOT NULL,
    `purchase_date` datetime NOT NULL,
    PRIMARY KEY (`id`),
    KEY `citizenid` (`citizenid`),
    KEY `plate` (`plate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `pt_vehicle_rentals` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `citizenid` varchar(50) NOT NULL,
    `vehicle_name` varchar(100) NOT NULL,
    `plate` varchar(10) NOT NULL,
    `company` varchar(100) NOT NULL,
    `daily_rate` decimal(8,2) NOT NULL,
    `rental_start` int(11) NOT NULL,
    `rental_end` int(11) NOT NULL,
    `total_cost` decimal(10,2) NOT NULL,
    `returned` tinyint(1) DEFAULT 0,
    `return_date` datetime DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `citizenid` (`citizenid`),
    KEY `plate` (`plate`),
    KEY `rental_end` (`rental_end`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `pt_transport_rides` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `passenger_id` varchar(50) NOT NULL,
    `driver_name` varchar(100) NOT NULL,
    `service_type` varchar(50) NOT NULL,
    `pickup_coords` text NOT NULL,
    `destination_coords` text NOT NULL,
    `distance` decimal(8,2) NOT NULL,
    `price` decimal(8,2) NOT NULL,
    `completed_at` datetime NOT NULL,
    PRIMARY KEY (`id`),
    KEY `passenger_id` (`passenger_id`),
    KEY `completed_at` (`completed_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `pt_driver_stats` (
    `citizenid` varchar(50) NOT NULL,
    `total_rides` int(11) DEFAULT 0,
    `total_earnings` decimal(12,2) DEFAULT 0.00,
    `rating` decimal(3,2) DEFAULT 4.50,
    `rating_count` int(11) DEFAULT 0,
    `last_ride` datetime DEFAULT NULL,
    `service_type` varchar(20) DEFAULT 'taxi',
    PRIMARY KEY (`citizenid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Insert sample Portuguese vehicle data
INSERT IGNORE INTO `pt_vehicle_data` (`model`, `brand`, `name`, `category`, `price_new`, `price_used`, `fuel_type`, `popular_in_portugal`) VALUES
('blista', 'renault', 'Renault Clio', 'citadino', 18500.00, 12000.00, 'gasoline', 1),
('asea', 'volkswagen', 'VW Golf', 'compacto', 25000.00, 16500.00, 'gasoline', 1),
('premier', 'toyota', 'Toyota Corolla', 'sedan', 28000.00, 18500.00, 'hybrid', 1),
('washington', 'seat', 'SEAT Leon', 'compacto', 22000.00, 14500.00, 'gasoline', 1),
('oracle', 'bmw', 'BMW Série 3', 'executivo', 45000.00, 28000.00, 'gasoline', 0),
('cognoscenti', 'mercedes', 'Mercedes Classe E', 'executivo', 55000.00, 35000.00, 'gasoline', 0),
('pcj', 'yamaha', 'Yamaha MT-07', 'mota', 8500.00, 5500.00, 'gasoline', 1),
('bati', 'honda', 'Honda CBR 600', 'mota', 12000.00, 7500.00, 'gasoline', 1),
('dilettante', 'toyota', 'Toyota Prius', 'hibrido', 32000.00, 20000.00, 'hybrid', 1),
('rhapsody', 'dacia', 'Dacia Sandero', 'citadino', 15000.00, 9500.00, 'gasoline', 1),
('gresley', 'toyota', 'Toyota RAV4', 'suv', 38000.00, 24000.00, 'hybrid', 1),
('cavalcade', 'nissan', 'Nissan X-Trail', 'suv', 35000.00, 22000.00, 'gasoline', 1),
('schafter2', 'audi', 'Audi A4', 'executivo', 42000.00, 26000.00, 'gasoline', 0),
('fugitive', 'hyundai', 'Hyundai i30', 'compacto', 23000.00, 15000.00, 'gasoline', 1),
('minivan', 'renault', 'Renault Espace', 'monovolume', 40000.00, 25000.00, 'gasoline', 1),
('journey', 'peugeot', 'Peugeot 5008', 'monovolume', 38000.00, 24000.00, 'gasoline', 1),
('prairie', 'citroen', 'Citroen C3', 'citadino', 17000.00, 11000.00, 'gasoline', 1),
('stanier', 'opel', 'Opel Astra', 'compacto', 24000.00, 15500.00, 'gasoline', 1),
('faggio2', 'vespa', 'Vespa Primavera', 'scooter', 4500.00, 2800.00, 'gasoline', 1),
('sanchez', 'honda', 'Honda CRF250L', 'trail', 7500.00, 4800.00, 'gasoline', 1);

-- Create dealership locations
INSERT IGNORE INTO `pt_dealerships` (`name`, `location`, `coords`, `type`, `brands`, `specialty`, `npc_model`, `npc_name`) VALUES
('AutoEuropa Lisboa', 'Lisboa', '{"x": -56.79, "y": -1096.58, "z": 26.42, "w": 25.0}', 'premium', 'volkswagen,audi,skoda,seat', 'Grupo Volkswagen', 'a_m_m_business_01', 'Carlos Silva'),
('Renault Porto', 'Porto', '{"x": -1255.6, "y": -361.16, "z": 36.91, "w": 26.61}', 'mainstream', 'renault,dacia,nissan', 'Aliança Renault-Nissan', 'a_m_y_business_02', 'João Pereira'),
('Toyota Coimbra', 'Coimbra', '{"x": 1204.5, "y": 2667.2, "z": 37.8, "w": 180.0}', 'mainstream', 'toyota,lexus', 'Híbridos e Elétricos', 'a_f_y_business_01', 'Ana Costa'),
('Caetano Baviera', 'Lisboa', '{"x": -1160.9, "y": -2007.1, "z": 13.2, "w": 135.0}', 'luxury', 'bmw,mercedes,audi', 'Veículos Premium', 'a_m_m_business_01', 'Miguel Santos'),
('Ford Braga', 'Braga', '{"x": -37.5, "y": -1108.5, "z": 26.4, "w": 160.0}', 'mainstream', 'ford,volvo', 'Comerciais e SUVs', 'a_m_y_business_03', 'Rui Oliveira');

-- Create rental companies
INSERT IGNORE INTO `pt_rental_companies` (`name`, `location_name`, `coords`, `fleet_data`, `npc_model`, `npc_name`) VALUES
('Avis Portugal', 'Aeroporto Lisboa', '{"x": -1037.5, "y": -2893.6, "z": 13.9, "w": 60.0}', '{"economy": [{"model": "blista", "name": "Renault Clio", "price_day": 25}]}', 'a_f_y_business_02', 'Sofia Rodrigues'),
('Hertz Portugal', 'Estação Oriente', '{"x": -537.8, "y": -2225.2, "z": 6.4, "w": 135.0}', '{"economy": [{"model": "blista", "name": "Renault Clio", "price_day": 27}]}', 'a_m_y_business_01', 'Tiago Fernandes'),
('Europcar Portugal', 'Aeroporto Faro', '{"x": -1613.0, "y": -1029.5, "z": 13.1, "w": 230.0}', '{"economy": [{"model": "blista", "name": "Renault Clio", "price_day": 24}]}', 'a_f_m_business_02', 'Carla Mendes');

-- Create transport services
INSERT IGNORE INTO `pt_transport_services` (`name`, `type`, `city`, `base_fare`, `per_km`, `phone_number`, `dispatch_coords`) VALUES
('Táxis de Lisboa', 'taxi', 'Lisboa', 3.50, 0.75, '211234567', '{"x": -234.5, "y": -867.2, "z": 30.5}'),
('Táxis do Porto', 'taxi', 'Porto', 3.25, 0.70, '223456789', '{"x": -1821.5, "y": -1207.3, "z": 13.0}'),
('Táxis de Coimbra', 'taxi', 'Coimbra', 3.00, 0.65, '239876543', '{"x": 1968.4, "y": 3815.7, "z": 33.4}'),
('Uber Portugal', 'rideshare', 'Nacional', 2.50, 0.60, 'app', '{"x": 0, "y": 0, "z": 0}'),
('Bolt Portugal', 'rideshare', 'Nacional', 2.30, 0.55, 'app', '{"x": 0, "y": 0, "z": 0}'),
('Free Now Portugal', 'rideshare', 'Nacional', 2.40, 0.58, 'app', '{"x": 0, "y": 0, "z": 0}');

-- Indexes for performance
CREATE INDEX idx_pt_vehicle_purchases_date ON pt_vehicle_purchases(purchase_date);
CREATE INDEX idx_pt_vehicle_rentals_active ON pt_vehicle_rentals(rental_end, returned);
CREATE INDEX idx_pt_transport_rides_date ON pt_transport_rides(completed_at);
CREATE INDEX idx_pt_driver_stats_rating ON pt_driver_stats(rating, total_rides);