-- VoltSight reference appliances (FR-23, FR-25): typical household appliances and their rated power.
-- Optional. Run once in the voltsight database, AFTER create_voltsight_schema.sql.
-- Safe to run again: a row with the same type and model is not added twice.
-- The values are typical sizes, not real brands: administrators can change them, or add real models,
-- in the app (/api/admin/appliance-references). Users compare their own appliances with these.
BEGIN;

INSERT INTO public.appliance_reference (appliance_type, brand, model, rated_power_w)
SELECT v.appliance_type, NULL, v.model, v.rated_power_w
FROM (VALUES
    ('AIR_CONDITIONER', '1 ton (12,000 BTU) inverter',      1100),
    ('AIR_CONDITIONER', '1.5 ton (18,000 BTU) inverter',    1650),
    ('AIR_CONDITIONER', '2 ton (24,000 BTU) inverter',      2200),
    ('REFRIGERATOR',    'Medium, about 400 litres',          150),
    ('REFRIGERATOR',    'Large, about 600 litres',           250),
    ('WASHING_MACHINE', 'Front load, 8 kg (with heating)',  2000),
    ('WASHING_MACHINE', 'Top load, 10 kg',                   500),
    ('WATER_HEATER',    'Electric, 50 litres',              2000),
    ('WATER_HEATER',    'Electric, 80 litres',              3000),
    ('ELECTRIC_HEATER', 'Oil radiator, 11 fins',            2000),
    ('ELECTRIC_HEATER', 'Fan heater',                       1500),
    ('TELEVISION',      'LED, 43 inch',                       80),
    ('TELEVISION',      'LED, 55 inch',                      120),
    ('OVEN',            'Electric oven, 60 cm',             2500),
    ('MICROWAVE',       '25 litres',                        1200),
    ('IRON',            'Steam iron',                       2000),
    ('LIGHTING',        'LED bulb',                           10),
    ('WATER_PUMP',      '0.5 hp',                            375),
    ('WATER_PUMP',      '1 hp',                              750)
) AS v(appliance_type, model, rated_power_w)
WHERE NOT EXISTS (
    SELECT 1 FROM public.appliance_reference r
    WHERE r.appliance_type = v.appliance_type AND r.brand IS NULL AND lower(r.model) = lower(v.model)
);

COMMIT;

-- Check: 19 rows the first time.
SELECT appliance_type, model, rated_power_w FROM public.appliance_reference ORDER BY appliance_type, rated_power_w;
