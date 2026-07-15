-- ---------------------------------------------------------
-- SERVICES TAXONOMY TABLES
-- ---------------------------------------------------------

-- Categories Table
CREATE TABLE categories (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name varchar(100) NOT NULL UNIQUE,
    slug varchar(100) NOT NULL UNIQUE,
    icon_url varchar(512),
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);

-- Services Table
CREATE TABLE services (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    category_id uuid NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
    name varchar(150) NOT NULL,
    description text,
    base_price numeric(10,2) NOT NULL DEFAULT 0.00 CHECK (base_price >= 0.00),
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);

-- Many-to-Many: Craftsman <-> Services mapping
CREATE TABLE craftsman_services (
    craftsman_id uuid NOT NULL REFERENCES craftsman_profiles(id) ON DELETE CASCADE,
    service_id uuid NOT NULL REFERENCES services(id) ON DELETE CASCADE,
    custom_price numeric(10,2) CHECK (custom_price >= 0.00),
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (craftsman_id, service_id)
);

-- ---------------------------------------------------------
-- UPDATED_AT TRIGGERS
-- ---------------------------------------------------------
CREATE TRIGGER trigger_update_categories_updated_at BEFORE UPDATE ON categories FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_update_services_updated_at BEFORE UPDATE ON services FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ---------------------------------------------------------
-- INDEXES
-- ---------------------------------------------------------
CREATE INDEX idx_services_category ON services(category_id);
CREATE INDEX idx_craftsman_services_service ON craftsman_services(service_id);

-- ---------------------------------------------------------
-- ROW-LEVEL SECURITY & POLICIES
-- ---------------------------------------------------------
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE services ENABLE ROW LEVEL SECURITY;
ALTER TABLE craftsman_services ENABLE ROW LEVEL SECURITY;

-- categories Policies
CREATE POLICY "Allow read access to active categories" ON categories
    FOR SELECT TO authenticated USING (is_active = true AND deleted_at IS NULL OR is_admin(auth.uid()));

CREATE POLICY "Admins manage categories" ON categories
    FOR ALL TO authenticated USING (is_admin(auth.uid())) WITH CHECK (is_admin(auth.uid()));

-- services Policies
CREATE POLICY "Allow read access to active services" ON services
    FOR SELECT TO authenticated USING (is_active = true AND deleted_at IS NULL OR is_admin(auth.uid()));

CREATE POLICY "Admins manage services" ON services
    FOR ALL TO authenticated USING (is_admin(auth.uid())) WITH CHECK (is_admin(auth.uid()));

-- craftsman_services Policies
CREATE POLICY "Allow read access to active craftsman services" ON craftsman_services
    FOR SELECT TO authenticated USING (is_active = true OR is_admin(auth.uid()));

CREATE POLICY "Allow craftsmen or admins to manage services" ON craftsman_services
    FOR ALL TO authenticated USING (auth.uid() = craftsman_id OR is_admin(auth.uid())) WITH CHECK (auth.uid() = craftsman_id OR is_admin(auth.uid()));
