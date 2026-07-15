-- ---------------------------------------------------------
-- BOOKINGS & DISPATCH TABLES
-- ---------------------------------------------------------

-- Bookings (Core Transaction Table)
CREATE TABLE bookings (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
    craftsman_id uuid REFERENCES craftsman_profiles(id) ON DELETE SET NULL,
    service_id uuid NOT NULL REFERENCES services(id) ON DELETE RESTRICT,
    status booking_status NOT NULL DEFAULT 'pending_matching',
    scheduled_at timestamptz, -- null for immediate/on-demand orders
    started_at timestamptz,
    completed_at timestamptz,
    address_text text NOT NULL,
    address_location geography(Point, 4326) NOT NULL,
    price numeric(10,2) NOT NULL CHECK (price >= 0.00),
    commission_rate numeric(5,2) NOT NULL DEFAULT 15.00 CHECK (commission_rate >= 0.00 AND commission_rate <= 100.00),
    commission_amount numeric(10,2) NOT NULL DEFAULT 0.00 CHECK (commission_amount >= 0.00),
    cancellation_reason text,
    cancelled_by uuid REFERENCES profiles(id) ON DELETE SET NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);

-- Booking Dispatches (Uber-like offers log)
CREATE TABLE booking_dispatches (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    booking_id uuid NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
    craftsman_id uuid NOT NULL REFERENCES craftsman_profiles(id) ON DELETE CASCADE,
    status dispatch_status NOT NULL DEFAULT 'offered',
    offered_at timestamptz NOT NULL DEFAULT now(),
    responded_at timestamptz
);

-- Booking Status Transition Audit Log
CREATE TABLE booking_status_history (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    booking_id uuid NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
    status booking_status NOT NULL,
    changed_by uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
    notes text,
    created_at timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------
-- UPDATED_AT TRIGGERS
-- ---------------------------------------------------------
CREATE TRIGGER trigger_update_bookings_updated_at BEFORE UPDATE ON bookings FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ---------------------------------------------------------
-- CACHED AGGREGATES TRIGGER
-- ---------------------------------------------------------
-- Trigger Function: Recalculate completed jobs count for Craftsmen
CREATE OR REPLACE FUNCTION update_craftsman_completed_jobs()
RETURNS TRIGGER AS $$
DECLARE
    target_craftsman_id uuid;
BEGIN
    IF TG_OP = 'DELETE' THEN
        target_craftsman_id = OLD.craftsman_id;
    ELSE
        target_craftsman_id = NEW.craftsman_id;
    END IF;

    IF target_craftsman_id IS NOT NULL AND EXISTS (SELECT 1 FROM public.craftsman_profiles WHERE id = target_craftsman_id) THEN
        UPDATE public.craftsman_profiles
        SET completed_jobs_count = (
            SELECT COUNT(*)::integer
            FROM public.bookings
            WHERE craftsman_id = target_craftsman_id
              AND status = 'completed'::public.booking_status
        )
        WHERE id = target_craftsman_id;
    END IF;

    RETURN NULL;
END;
$$ language plpgsql security definer set search_path = '';

-- Revoke direct execution to prevent manual trigger execution via public RPC
REVOKE EXECUTE ON FUNCTION update_craftsman_completed_jobs() FROM PUBLIC, anon, authenticated;

CREATE TRIGGER trigger_recalculate_craftsman_jobs
AFTER INSERT OR UPDATE OR DELETE ON bookings
FOR EACH ROW EXECUTE FUNCTION update_craftsman_completed_jobs();

-- ---------------------------------------------------------
-- INDEXES
-- ---------------------------------------------------------
CREATE INDEX idx_bookings_customer ON bookings(customer_id);
CREATE INDEX idx_bookings_craftsman ON bookings(craftsman_id);
CREATE INDEX idx_bookings_service ON bookings(service_id);
CREATE INDEX idx_bookings_status ON bookings(status);
CREATE INDEX idx_bookings_scheduled_at ON bookings(scheduled_at);

CREATE INDEX idx_booking_dispatches_booking ON booking_dispatches(booking_id);
CREATE INDEX idx_booking_dispatches_craftsman ON booking_dispatches(craftsman_id);
CREATE INDEX idx_booking_status_history_booking ON booking_status_history(booking_id);

-- PostGIS Spatial Index (GIST) on booking address location
CREATE INDEX idx_bookings_address_geom ON bookings USING gist(address_location);

-- ---------------------------------------------------------
-- ROW-LEVEL SECURITY & POLICIES
-- ---------------------------------------------------------
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE booking_dispatches ENABLE ROW LEVEL SECURITY;
ALTER TABLE booking_status_history ENABLE ROW LEVEL SECURITY;

-- bookings Policies
CREATE POLICY "Allow users to read their linked bookings" ON bookings
    FOR SELECT TO authenticated USING ((select auth.uid()) = customer_id OR (select auth.uid()) = craftsman_id OR is_admin());

CREATE POLICY "Allow customers to create bookings" ON bookings
    FOR INSERT TO authenticated WITH CHECK ((select auth.uid()) = customer_id);

CREATE POLICY "Allow customers/craftsmen/admins to update bookings" ON bookings
    FOR UPDATE TO authenticated USING ((select auth.uid()) = customer_id OR (select auth.uid()) = craftsman_id OR is_admin()) WITH CHECK ((select auth.uid()) = customer_id OR (select auth.uid()) = craftsman_id OR is_admin());

-- booking_dispatches Policies
CREATE POLICY "Allow booking customers or admins to view dispatches" ON booking_dispatches
    FOR SELECT TO authenticated USING (
        is_admin() OR 
        EXISTS (SELECT 1 FROM bookings b WHERE b.id = booking_id AND b.customer_id = (select auth.uid()))
    );

CREATE POLICY "Allow craftsmen or admins to manage dispatches" ON booking_dispatches
    FOR ALL TO authenticated USING ((select auth.uid()) = craftsman_id OR is_admin()) WITH CHECK ((select auth.uid()) = craftsman_id OR is_admin());

-- booking_status_history Policies
CREATE POLICY "Allow participants or admins to view status history" ON booking_status_history
    FOR SELECT TO authenticated USING (
        is_admin() OR 
        EXISTS (SELECT 1 FROM bookings b WHERE b.id = booking_id AND (b.customer_id = (select auth.uid()) OR b.craftsman_id = (select auth.uid())))
    );

-- Deferred craftsman_locations SELECT Policy (requires bookings table to exist)
CREATE POLICY "Allow customers or admins to view locations" ON craftsman_locations
    FOR SELECT TO authenticated USING (
        is_admin() OR 
        EXISTS (
            SELECT 1 FROM bookings b 
            WHERE b.craftsman_id = craftsman_id 
              AND b.customer_id = (select auth.uid()) 
              AND b.status IN ('accepted'::booking_status, 'arriving'::booking_status, 'in_progress'::booking_status)
        ) OR
        EXISTS (
            SELECT 1 FROM craftsman_profiles cp 
            WHERE cp.id = craftsman_id 
              AND cp.is_online = true 
              AND cp.verification_status = 'verified'::verification_status
        )
    );
