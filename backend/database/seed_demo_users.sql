-- VoltSight demo users. DEVELOPMENT ONLY: the passwords below are public, never run this on a real server.
-- Run in the voltsight database, AFTER create_voltsight_schema.sql.
-- Safe to run again: emails that already exist are left unchanged.
--
--   Email                  Password      Role
--   admin@voltsight.test   Admin@12345   ADMIN
--   demo1@voltsight.test   Demo@12345    USER (Arabic)
--   demo2@voltsight.test   Demo@12345    USER (English)
--
-- Passwords are stored as BCrypt hashes (work factor 12), like the backend does.
-- Emails must be lower case, because the backend lower-cases them at login.
BEGIN;

INSERT INTO public.app_user (full_name, email, mobile, password_hash, role, language, consent_at)
SELECT v.full_name, v.email, v.mobile, v.password_hash, v.role, v.language, CURRENT_TIMESTAMP
FROM (VALUES
    (1, 'VoltSight Admin', 'admin@voltsight.test', '0790000001',
        '$2a$12$Eubfzj3NS1y2MCeduxckiOfDMYuxm8Sumi46jatoiD7QRX/VhjfjO', 'ADMIN', 'en'),
    (2, 'مستخدم تجريبي', 'demo1@voltsight.test', '0790000002',
        '$2a$12$pfrjieoVBx7.GM7xznALqOjCYNFsJaeV1hNduQ347zmiWVPhdN16e', 'USER', 'ar'),
    (3, 'Demo User', 'demo2@voltsight.test', '0790000003',
        '$2a$12$5mB7E50XHAFXqkZg4M3pfOeEdx.j6wJ5xYpuCmBs79hdteY1/nY5C', 'USER', 'en')
) AS v(sort_order, full_name, email, mobile, password_hash, role, language)
WHERE NOT EXISTS (SELECT 1 FROM public.app_user u WHERE u.email = v.email)
ORDER BY v.sort_order;

COMMIT;

-- Verification: should list the 3 demo users.
SELECT user_id, full_name, email, role, language, is_active
FROM public.app_user
WHERE email IN ('admin@voltsight.test', 'demo1@voltsight.test', 'demo2@voltsight.test')
ORDER BY user_id;
