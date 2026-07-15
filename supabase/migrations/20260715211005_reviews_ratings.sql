-- ---------------------------------------------------------
-- REVIEWS & RATINGS TABLES
-- ---------------------------------------------------------

-- Reviews Table (Transactional feedback)
CREATE TABLE reviews (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    booking_id uuid NOT NULL UNIQUE REFERENCES bookings(id) ON DELETE RESTRICT,
    reviewer_id uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
    reviewee_id uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
    rating integer NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT reviewer_and_reviewee_different CHECK (reviewer_id <> reviewee_id)
);

-- ---------------------------------------------------------
-- UPDATED_AT TRIGGERS
-- ---------------------------------------------------------
CREATE TRIGGER trigger_update_reviews_updated_at BEFORE UPDATE ON reviews FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ---------------------------------------------------------
-- CACHED RATINGS TRIGGER
-- ---------------------------------------------------------
-- Trigger Function: Recalculate average rating for Craftsmen
CREATE OR REPLACE FUNCTION update_craftsman_rating()
RETURNS TRIGGER AS $$
DECLARE
    target_craftsman_id uuid;
BEGIN
    IF TG_OP = 'DELETE' THEN
        target_craftsman_id = OLD.reviewee_id;
    ELSE
        target_craftsman_id = NEW.reviewee_id;
    END IF;

    -- Update average rating if target is a craftsman
    IF EXISTS (SELECT 1 FROM public.craftsman_profiles WHERE id = target_craftsman_id) THEN
        UPDATE public.craftsman_profiles
        SET average_rating = (
            SELECT COALESCE(AVG(rating)::numeric(3,2), 0.00)
            FROM public.reviews
            WHERE reviewee_id = target_craftsman_id
        )
        WHERE id = target_craftsman_id;
    END IF;

    RETURN NULL;
END;
$$ language plpgsql security definer set search_path = '';

-- Revoke direct execution to prevent manual trigger execution via public RPC
REVOKE EXECUTE ON FUNCTION update_craftsman_rating() FROM PUBLIC, anon, authenticated;

CREATE TRIGGER trigger_recalculate_craftsman_rating
AFTER INSERT OR UPDATE OR DELETE ON reviews
FOR EACH ROW EXECUTE FUNCTION update_craftsman_rating();

-- ---------------------------------------------------------
-- INDEXES
-- ---------------------------------------------------------
CREATE INDEX idx_reviews_reviewer ON reviews(reviewer_id);
CREATE INDEX idx_reviews_reviewee ON reviews(reviewee_id);

-- ---------------------------------------------------------
-- ROW-LEVEL SECURITY & POLICIES
-- ---------------------------------------------------------
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;

-- reviews Policies
CREATE POLICY "Allow read access to all reviews" ON reviews
    FOR SELECT TO authenticated USING (true);

CREATE POLICY "Allow booking customer to create reviews" ON reviews
    FOR INSERT TO authenticated WITH CHECK (
        (select auth.uid()) = reviewer_id AND 
        EXISTS (SELECT 1 FROM bookings b WHERE b.id = booking_id AND (b.customer_id = (select auth.uid()) OR b.craftsman_id = (select auth.uid())))
    );
