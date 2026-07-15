-- ---------------------------------------------------------
-- IDENTITY & PROFILES TABLES
-- ---------------------------------------------------------

-- Profiles table (extends auth.users)
CREATE TABLE profiles (
    id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    role user_role NOT NULL DEFAULT 'customer',
    full_name varchar(255),
    phone_number varchar(50) UNIQUE,
    avatar_url varchar(512),
    status user_status NOT NULL DEFAULT 'active',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);

-- Craftsman Profiles table (extends profiles for craftsmen)
CREATE TABLE craftsman_profiles (
    id uuid PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
    bio text,
    experience_years integer CHECK (experience_years >= 0),
    verification_status verification_status NOT NULL DEFAULT 'unverified',
    is_online boolean NOT NULL DEFAULT false,
    average_rating numeric(3,2) NOT NULL DEFAULT 0.00 CHECK (average_rating >= 0.00 AND average_rating <= 5.00),
    completed_jobs_count integer NOT NULL DEFAULT 0 CHECK (completed_jobs_count >= 0),
    search_radius_meters integer NOT NULL DEFAULT 10000 CHECK (search_radius_meters > 0),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

-- Craftsman Real-time Locations
CREATE TABLE craftsman_locations (
    craftsman_id uuid PRIMARY KEY REFERENCES craftsman_profiles(id) ON DELETE CASCADE,
    location geography(Point, 4326) NOT NULL,
    updated_at timestamptz NOT NULL DEFAULT now()
);

-- Craftsman Verification Documents
CREATE TABLE craftsman_documents (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    craftsman_id uuid NOT NULL REFERENCES craftsman_profiles(id) ON DELETE CASCADE,
    document_type varchar(100) NOT NULL,
    document_url varchar(512) NOT NULL,
    status verification_status NOT NULL DEFAULT 'pending',
    rejection_reason text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------
-- UPDATED_AT TRIGGERS
-- ---------------------------------------------------------
CREATE TRIGGER trigger_update_profiles_updated_at BEFORE UPDATE ON profiles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_update_craftsman_profiles_updated_at BEFORE UPDATE ON craftsman_profiles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_update_craftsman_documents_updated_at BEFORE UPDATE ON craftsman_documents FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ---------------------------------------------------------
-- INDEXES
-- ---------------------------------------------------------
CREATE INDEX idx_profiles_role ON profiles(role);
CREATE INDEX idx_profiles_status ON profiles(status);
CREATE INDEX idx_craftsman_profiles_online ON craftsman_profiles(is_online, verification_status);
CREATE INDEX idx_craftsman_documents_craftsman ON craftsman_documents(craftsman_id);

-- PostGIS Spatial Index (GIST) for real-time location queries
CREATE INDEX idx_craftsman_locations_geom ON craftsman_locations USING gist(location);

-- ---------------------------------------------------------
-- ROW-LEVEL SECURITY & POLICIES
-- ---------------------------------------------------------

-- Helper to check if the current user is an Admin
-- security definer function checks role without user input, preventing IDOR/BOLA.
CREATE OR REPLACE FUNCTION is_admin()
RETURNS boolean AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.profiles 
        WHERE id = (select auth.uid()) AND role = 'admin'::public.user_role
    );
END;
$$ language plpgsql security definer set search_path = '';

-- Revoke direct execution to prevent manual abuse via PostgREST RPC
REVOKE EXECUTE ON FUNCTION is_admin() FROM PUBLIC, anon, authenticated;
-- Grant execute permissions specifically to authenticated and service_role for RLS checks
GRANT EXECUTE ON FUNCTION is_admin() TO authenticated, service_role;

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE craftsman_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE craftsman_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE craftsman_documents ENABLE ROW LEVEL SECURITY;

-- profiles Policies
CREATE POLICY "Allow public read access to active profiles" ON profiles
    FOR SELECT TO authenticated USING (status = 'active' OR is_admin());

CREATE POLICY "Allow users to update their own profile" ON profiles
    FOR UPDATE TO authenticated USING ((select auth.uid()) = id OR is_admin()) WITH CHECK ((select auth.uid()) = id OR is_admin());

-- craftsman_profiles Policies
CREATE POLICY "Allow public read access to verified craftsman profiles" ON craftsman_profiles
    FOR SELECT TO authenticated USING (verification_status = 'verified' OR is_admin() OR (select auth.uid()) = id);

CREATE POLICY "Allow craftsmen or admins to manage profiles" ON craftsman_profiles
    FOR ALL TO authenticated USING ((select auth.uid()) = id OR is_admin()) WITH CHECK ((select auth.uid()) = id OR is_admin());

-- craftsman_locations Policies (SELECT policy added in bookings migration)
CREATE POLICY "Allow craftsmen to manage location" ON craftsman_locations
    FOR ALL TO authenticated USING ((select auth.uid()) = craftsman_id OR is_admin()) WITH CHECK ((select auth.uid()) = craftsman_id OR is_admin());

-- craftsman_documents Policies
CREATE POLICY "Allow craftsmen and admins to view documents" ON craftsman_documents
    FOR SELECT TO authenticated USING ((select auth.uid()) = craftsman_id OR is_admin());

CREATE POLICY "Allow craftsmen or admins to upload/modify documents" ON craftsman_documents
    FOR ALL TO authenticated USING ((select auth.uid()) = craftsman_id OR is_admin()) WITH CHECK ((select auth.uid()) = craftsman_id OR is_admin());
