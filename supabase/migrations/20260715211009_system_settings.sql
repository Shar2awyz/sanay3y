-- ---------------------------------------------------------
-- SYSTEM CONFIGURATIONS TABLES
-- ---------------------------------------------------------

CREATE TABLE system_settings (
    key varchar(100) PRIMARY KEY,
    value jsonb NOT NULL,
    updated_at timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------
-- UPDATED_AT TRIGGER
-- ---------------------------------------------------------
CREATE TRIGGER trigger_update_system_settings_updated_at BEFORE UPDATE ON system_settings FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ---------------------------------------------------------
-- ROW-LEVEL SECURITY & POLICIES
-- ---------------------------------------------------------
ALTER TABLE system_settings ENABLE ROW LEVEL SECURITY;

-- Allow read access to all authenticated users for settings, but only Admins can write
CREATE POLICY "Allow public read access to system settings" ON system_settings
    FOR SELECT TO authenticated USING (true);

CREATE POLICY "Admins manage system settings" ON system_settings
    FOR ALL TO authenticated USING (is_admin()) WITH CHECK (is_admin());
