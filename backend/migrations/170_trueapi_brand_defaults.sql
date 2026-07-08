-- Rebrand legacy default visible site settings to TrueAPI.
-- Keep administrator-customized values intact.

INSERT INTO settings (key, value, updated_at)
VALUES ('site_name', 'TrueAPI', NOW())
ON CONFLICT (key) DO UPDATE
SET value = EXCLUDED.value,
    updated_at = NOW()
WHERE settings.value IS NULL
   OR TRIM(settings.value) = ''
   OR settings.value = 'Sub2API';

INSERT INTO settings (key, value, updated_at)
VALUES ('site_subtitle', 'AI API Gateway Console', NOW())
ON CONFLICT (key) DO UPDATE
SET value = EXCLUDED.value,
    updated_at = NOW()
WHERE settings.value IS NULL
   OR TRIM(settings.value) = ''
   OR settings.value = 'Subscription to API Conversion Platform';

INSERT INTO settings (key, value, updated_at)
VALUES ('site_logo', '/logo.png', NOW())
ON CONFLICT (key) DO UPDATE
SET value = EXCLUDED.value,
    updated_at = NOW()
WHERE settings.value IS NULL
   OR TRIM(settings.value) = '';
