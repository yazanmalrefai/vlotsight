SELECT
    m.meter_number,
    u.full_name,
    g.name_ar AS governorate,
    c.code AS company,
    m.category_code
FROM public.meter m
JOIN public.app_user u ON u.user_id = m.user_id
JOIN public.governorate g ON g.gov_code = m.gov_code
JOIN public.distribution_company c ON c.company_id = m.company_id
ORDER BY m.meter_number;