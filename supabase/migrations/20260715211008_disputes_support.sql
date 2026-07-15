-- ---------------------------------------------------------
-- ESCALATIONS & SUPPORT TABLES
-- ---------------------------------------------------------

-- Booking Disputes
CREATE TABLE disputes (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    booking_id uuid NOT NULL UNIQUE REFERENCES bookings(id) ON DELETE RESTRICT,
    reporter_id uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
    reason text NOT NULL,
    status dispute_status NOT NULL DEFAULT 'open',
    admin_notes text,
    resolved_by uuid REFERENCES profiles(id) ON DELETE SET NULL,
    resolved_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------
-- UPDATED_AT TRIGGER
-- ---------------------------------------------------------
CREATE TRIGGER trigger_update_disputes_updated_at BEFORE UPDATE ON disputes FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ---------------------------------------------------------
-- INDEXES
-- ---------------------------------------------------------
CREATE INDEX idx_disputes_booking ON disputes(booking_id);

-- ---------------------------------------------------------
-- ROW-LEVEL SECURITY & POLICIES
-- ---------------------------------------------------------
ALTER TABLE disputes ENABLE ROW LEVEL SECURITY;

-- disputes Policies
CREATE POLICY "Allow participants and admins to view disputes" ON disputes
    FOR SELECT TO authenticated USING (
        (select auth.uid()) = reporter_id OR 
        is_admin() OR 
        EXISTS (SELECT 1 FROM bookings b WHERE b.id = booking_id AND (b.customer_id = (select auth.uid()) OR b.craftsman_id = (select auth.uid())))
    );

CREATE POLICY "Allow participants to create disputes" ON disputes
    FOR INSERT TO authenticated WITH CHECK (
        (select auth.uid()) = reporter_id AND 
        EXISTS (SELECT 1 FROM bookings b WHERE b.id = booking_id AND (b.customer_id = (select auth.uid()) OR b.craftsman_id = (select auth.uid())))
    );

CREATE POLICY "Admins manage disputes" ON disputes
    FOR ALL TO authenticated USING (is_admin()) WITH CHECK (is_admin());
