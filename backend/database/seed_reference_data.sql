-- VoltSight reference data: governorates and electricity distribution companies.
-- Run once in the voltsight database, AFTER create_voltsight_schema.sql.
-- Safe to run again: rows that already exist are left unchanged.
-- Every meter needs a governorate and a company, so no meter can be added without this data.
BEGIN;

-- The 12 governorates of Jordan. Codes are the ISO 3166-2:JO codes without the "JO-" prefix.
INSERT INTO public.governorate (gov_code, name_en, name_ar)
VALUES
    ('AM', 'Amman',   'عمّان'),
    ('IR', 'Irbid',   'إربد'),
    ('AZ', 'Zarqa',   'الزرقاء'),
    ('BA', 'Balqa',   'البلقاء'),
    ('MD', 'Madaba',  'مادبا'),
    ('MA', 'Mafraq',  'المفرق'),
    ('JA', 'Jerash',  'جرش'),
    ('AJ', 'Ajloun',  'عجلون'),
    ('KA', 'Karak',   'الكرك'),
    ('AT', 'Tafilah', 'الطفيلة'),
    ('MN', 'Ma''an',  'معان'),
    ('AQ', 'Aqaba',   'العقبة')
ON CONFLICT DO NOTHING;

-- The 3 distribution companies. WHERE NOT EXISTS (not ON CONFLICT) so running
-- the script again does not use up company_id values.
INSERT INTO public.distribution_company (code, name)
SELECT v.code, v.name
FROM (VALUES
    (1, 'JEPCO', 'Jordan Electric Power Company'),
    (2, 'IDECO', 'Irbid District Electricity Company'),
    (3, 'EDCO',  'Electricity Distribution Company')
) AS v(sort_order, code, name)
WHERE NOT EXISTS (SELECT 1 FROM public.distribution_company c WHERE c.code = v.code)
ORDER BY v.sort_order;

COMMIT;
