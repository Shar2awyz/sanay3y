-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "postgis";

-- Create custom enum types
CREATE TYPE user_role AS ENUM ('customer', 'craftsman', 'admin');
CREATE TYPE user_status AS ENUM ('active', 'suspended', 'deleted');
CREATE TYPE verification_status AS ENUM ('unverified', 'pending', 'verified', 'rejected');
CREATE TYPE booking_status AS ENUM ('pending_matching', 'offered', 'accepted', 'arriving', 'in_progress', 'completed', 'cancelled', 'disputed');
CREATE TYPE dispatch_status AS ENUM ('offered', 'accepted', 'rejected', 'expired');
CREATE TYPE message_type AS ENUM ('text', 'image', 'location');
CREATE TYPE transaction_type AS ENUM ('deposit', 'withdrawal', 'payout', 'payment', 'refund', 'commission');
CREATE TYPE payout_status AS ENUM ('pending', 'approved', 'rejected', 'processed');
CREATE TYPE dispute_status AS ENUM ('open', 'investigating', 'resolved_refunded', 'resolved_payout', 'dismissed');

-- Shared trigger function to update updated_at timestamps
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ language plpgsql;
