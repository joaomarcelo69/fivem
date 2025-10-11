-- 🇵🇹 Portuguese Vehicle System - Configuration

Config = {}

-- General settings
Config.Framework = "qb-core" -- or "esx"
Config.Target = "qb-target" -- or "ox_target"
Config.Menu = "qb-menu" -- or "ox_lib"
Config.Input = "qb-input" -- or "ox_lib"
Config.Notify = "qb-core" -- or "ox_lib"

-- Vehicle system settings
Config.VehicleSpawnRadius = 5.0 -- Distance from dealership to spawn preview vehicles
Config.PreviewTime = 30000 -- Time in ms to keep preview vehicle (30 seconds)
Config.MaxRentalDays = 30 -- Maximum rental period
Config.RentalCheckInterval = 60000 -- Check for expired rentals every minute

-- Portuguese market settings
Config.IVA = 0.23 -- Portuguese VAT (23%)
Config.DefaultIUC = 65 -- Default road tax in euros
Config.InsuranceDaily = 8 -- Daily insurance cost for rentals

-- Taxi/Transport settings
Config.MaxRideDistance = 10000 -- Maximum ride distance in meters (10km)
Config.DriverTimeout = 120 -- Time to wait for driver response (2 minutes)
Config.NPCFallback = true -- Use NPC drivers if no players available
Config.PlayerDriverPriority = true -- Always prioritize player drivers

-- Surge pricing settings
Config.SurgeEnabled = true
Config.SurgeMultipliers = {
    normal = 1.0,
    busy = 1.3,
    peak = 1.5,
    extreme = 2.0
}

-- Portuguese vehicle categories and IUC rates
Config.VehicleCategories = {
    citadino = {iuc = 45, name = "Citadino"},
    compacto = {iuc = 65, name = "Compacto"},
    sedan = {iuc = 85, name = "Sedan"},
    executivo = {iuc = 150, name = "Executivo"},
    suv = {iuc = 120, name = "SUV"},
    monovolume = {iuc = 100, name = "Monovolume"},
    mota = {iuc = 25, name = "Motociclo"},
    scooter = {iuc = 15, name = "Scooter"},
    trail = {iuc = 30, name = "Trail"},
    hibrido = {iuc = 35, name = "Híbrido"},
    eletrico = {iuc = 0, name = "Elétrico"} -- Electric vehicles exempt
}

-- Business size limits (adjusted for Portuguese RP)
Config.BusinessSizes = {
    pequena = {
        max_employees = 3, -- Perfect for small Portuguese RP
        max_vehicles = 5,
        max_locations = 1,
        description = "Negócio familiar"
    },
    media = {
        max_employees = 8, -- Realistic for medium RP business
        max_vehicles = 15,
        max_locations = 2,
        description = "Empresa estabelecida"
    },
    grande = {
        max_employees = 15, -- Maximum for large RP enterprises
        max_vehicles = 30,
        max_locations = 4,
        description = "Grande empresa regional"
    }
}

-- Portuguese license plate formats
Config.PlateFormats = {
    "XX-00-XX", -- New format (most common)
    "00-XX-00", -- Old format (still valid)
    "00-00-XX"  -- Alternative format
}

-- Real Portuguese car brands available in dealerships
Config.CarBrands = {
    volkswagen = {
        name = "Volkswagen",
        country = "Alemanha",
        popular = true,
        models = {"Golf", "Polo", "Passat", "Tiguan"}
    },
    renault = {
        name = "Renault",
        country = "França", 
        popular = true,
        models = {"Clio", "Mégane", "Captur", "Kadjar"}
    },
    toyota = {
        name = "Toyota",
        country = "Japão",
        popular = true,
        models = {"Corolla", "Yaris", "RAV4", "Prius"}
    },
    peugeot = {
        name = "Peugeot",
        country = "França",
        popular = true,
        models = {"208", "308", "3008", "5008"}
    },
    seat = {
        name = "SEAT",
        country = "Espanha",
        popular = true,
        models = {"Ibiza", "Leon", "Arona", "Ateca"}
    },
    bmw = {
        name = "BMW",
        country = "Alemanha",
        popular = false,
        models = {"Série 1", "Série 3", "X1", "X3"}
    },
    mercedes = {
        name = "Mercedes-Benz",
        country = "Alemanha",
        popular = false,
        models = {"Classe A", "Classe C", "GLA", "GLC"}
    },
    audi = {
        name = "Audi",
        country = "Alemanha",
        popular = false,
        models = {"A1", "A3", "A4", "Q3"}
    }
}

-- Portuguese dealership chains (real ones)
Config.DealershipChains = {
    autoeuropa = {
        name = "AutoEuropa",
        brands = {"volkswagen", "audi", "skoda", "seat"},
        locations = {"Lisboa", "Porto", "Coimbra"}
    },
    caetano = {
        name = "Grupo Salvador Caetano",
        brands = {"toyota", "lexus", "hyundai", "volkswagen"},
        locations = {"Vila Nova de Gaia", "Lisboa", "Coimbra"}
    },
    santogal = {
        name = "Santogal",
        brands = {"renault", "dacia", "nissan"},
        locations = {"Lisboa", "Setúbal", "Évora"}
    },
    bavaria = {
        name = "Caetano Bavaria",
        brands = {"bmw", "mercedes", "audi"},
        locations = {"Lisboa", "Porto"}
    }
}

-- Portuguese rental companies (real ones)
Config.RentalCompanies = {
    avis = {
        name = "Avis Portugal",
        website = "avis.pt",
        phone = "707 201 002",
        locations = {"Aeroportos", "Cidades", "Estações"}
    },
    hertz = {
        name = "Hertz Portugal", 
        website = "hertz.pt",
        phone = "707 200 038",
        locations = {"Aeroportos", "Centros Urbanos"}
    },
    europcar = {
        name = "Europcar Portugal",
        website = "europcar.pt", 
        phone = "707 200 176",
        locations = {"Aeroportos", "Estações", "Hotéis"}
    },
    sixt = {
        name = "Sixt Portugal",
        website = "sixt.pt",
        phone = "707 500 400",
        locations = {"Aeroportos", "Centros Urbanos"}
    }
}

-- Portuguese taxi companies by city
Config.TaxiCompanies = {
    lisboa = {
        name = "Táxis de Lisboa",
        phone = "211 234 567",
        color = "cream",
        base_fare = 3.50,
        per_km = 0.75
    },
    porto = {
        name = "Táxis do Porto",
        phone = "223 456 789", 
        color = "white",
        base_fare = 3.25,
        per_km = 0.70
    },
    coimbra = {
        name = "Táxis de Coimbra",
        phone = "239 876 543",
        color = "yellow",
        base_fare = 3.00,
        per_km = 0.65
    },
    faro = {
        name = "Táxis de Faro",
        phone = "289 123 456",
        color = "blue",
        base_fare = 3.20,
        per_km = 0.68
    }
}

-- Ride-sharing services in Portugal
Config.RideshareServices = {
    uber = {
        name = "Uber Portugal",
        app_name = "Uber",
        types = {
            uberx = {name = "UberX", base_fare = 2.50, per_km = 0.60},
            comfort = {name = "Uber Comfort", base_fare = 4.00, per_km = 0.90},
            green = {name = "Uber Green", base_fare = 2.80, per_km = 0.65}
        }
    },
    bolt = {
        name = "Bolt Portugal",
        app_name = "Bolt",
        types = {
            bolt = {name = "Bolt", base_fare = 2.30, per_km = 0.55},
            premium = {name = "Bolt Premium", base_fare = 3.50, per_km = 0.85}
        }
    },
    freenow = {
        name = "Free Now Portugal",
        app_name = "Free Now",
        types = {
            freenow = {name = "Free Now", base_fare = 2.40, per_km = 0.58}
        }
    }
}

-- Portuguese city coordinates (for spawning taxis/services)
Config.Cities = {
    lisboa = {
        name = "Lisboa",
        coords = {x = -203.5, y = -1308.1, z = 31.3},
        population = 545000,
        taxi_density = "high"
    },
    porto = {
        name = "Porto", 
        coords = {x = -1821.5, y = -1207.3, z = 13.0},
        population = 237000,
        taxi_density = "medium"
    },
    coimbra = {
        name = "Coimbra",
        coords = {x = 1968.4, y = 3815.7, z = 33.4},
        population = 105000,
        taxi_density = "low"
    },
    faro = {
        name = "Faro",
        coords = {x = -1613.0, y = -1029.5, z = 13.1},
        population = 65000,
        taxi_density = "medium" -- Higher due to tourism
    }
}

-- Debug settings
Config.Debug = {
    enabled = false,
    showCoords = false,
    verboseLogging = false,
    testMode = false
}

-- Localization
Config.Locale = 'pt' -- Portuguese by default

return Config