-- ---------------------------------------------------------
-- WALLETS, FINANCIALS & PAYOUTS TABLES
-- ---------------------------------------------------------

-- User Wallets
CREATE TABLE wallets (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id uuid NOT NULL UNIQUE REFERENCES profiles(id) ON DELETE RESTRICT,
    balance numeric(12,2) NOT NULL DEFAULT 0.00,
    currency varchar(3) NOT NULL DEFAULT 'EGP',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

-- Ledger-style Transactions
CREATE TABLE wallet_transactions (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    wallet_id uuid NOT NULL REFERENCES wallets(id) ON DELETE RESTRICT,
    amount numeric(12,2) NOT NULL, -- positive for credit, negative for debit
    type transaction_type NOT NULL,
    booking_id uuid REFERENCES bookings(id) ON DELETE SET NULL,
    reference_id varchar(100), -- external Gateway payment/payout tracking
    description text,
    created_at timestamptz NOT NULL DEFAULT now()
);

-- Payout Requests
CREATE TABLE payout_requests (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    craftsman_id uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
    amount numeric(12,2) NOT NULL CHECK (amount > 0.00),
    status payout_status NOT NULL DEFAULT 'pending',
    rejection_reason text,
    processed_at timestamptz,
    processed_by uuid REFERENCES profiles(id) ON DELETE SET NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------
-- UPDATED_AT TRIGGERS
-- ---------------------------------------------------------
CREATE TRIGGER trigger_update_wallets_updated_at BEFORE UPDATE ON wallets FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trigger_update_payout_requests_updated_at BEFORE UPDATE ON payout_requests FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ---------------------------------------------------------
-- LEDGER BALANCING TRIGGER
-- ---------------------------------------------------------
-- Trigger Function: Recalculate and update wallet balance upon ledger transactions
CREATE OR REPLACE FUNCTION update_wallet_balance()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE public.wallets
        SET balance = balance + NEW.amount
        WHERE id = NEW.wallet_id;
    ELSIF TG_OP = 'UPDATE' THEN
        UPDATE public.wallets
        SET balance = balance - OLD.amount + NEW.amount
        WHERE id = NEW.wallet_id;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE public.wallets
        SET balance = balance - OLD.amount
        WHERE id = OLD.wallet_id;
    END IF;
    RETURN NULL;
END;
$$ language plpgsql security definer set search_path = '';

-- Revoke direct execution to prevent manual trigger execution via public RPC
REVOKE EXECUTE ON FUNCTION update_wallet_balance() FROM PUBLIC, anon, authenticated;

CREATE TRIGGER trigger_update_wallet_balance
AFTER INSERT OR UPDATE OR DELETE ON wallet_transactions
FOR EACH ROW EXECUTE FUNCTION update_wallet_balance();

-- ---------------------------------------------------------
-- INDEXES
-- ---------------------------------------------------------
CREATE INDEX idx_wallet_transactions_wallet ON wallet_transactions(wallet_id, created_at DESC);
CREATE INDEX idx_wallet_transactions_booking ON wallet_transactions(booking_id);
CREATE INDEX idx_payout_requests_craftsman ON payout_requests(craftsman_id);

-- ---------------------------------------------------------
-- ROW-LEVEL SECURITY & POLICIES
-- ---------------------------------------------------------
ALTER TABLE wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE wallet_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE payout_requests ENABLE ROW LEVEL SECURITY;

-- wallets Policies
CREATE POLICY "Allow users and admins to view wallets" ON wallets
    FOR SELECT TO authenticated USING ((select auth.uid()) = profile_id OR is_admin());

-- wallet_transactions Policies
CREATE POLICY "Allow users and admins to view wallet transactions" ON wallet_transactions
    FOR SELECT TO authenticated USING (
        is_admin() OR 
        EXISTS (SELECT 1 FROM wallets w WHERE w.id = wallet_id AND w.profile_id = (select auth.uid()))
    );

-- payout_requests Policies
CREATE POLICY "Allow craftsmen and admins to view payouts" ON payout_requests
    FOR SELECT TO authenticated USING ((select auth.uid()) = craftsman_id OR is_admin());

CREATE POLICY "Allow craftsmen to request payout" ON payout_requests
    FOR INSERT TO authenticated WITH CHECK ((select auth.uid()) = craftsman_id);

CREATE POLICY "Admins manage payouts" ON payout_requests
    FOR ALL TO authenticated USING (is_admin()) WITH CHECK (is_admin());
