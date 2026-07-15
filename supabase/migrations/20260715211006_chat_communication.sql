-- ---------------------------------------------------------
-- CHAT & REALTIME COMMUNICATION TABLES
-- ---------------------------------------------------------

-- Chat Channels Scoped to Bookings
CREATE TABLE chat_channels (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    booking_id uuid NOT NULL UNIQUE REFERENCES bookings(id) ON DELETE CASCADE,
    created_at timestamptz NOT NULL DEFAULT now(),
    closed_at timestamptz
);

-- Chat Messages
CREATE TABLE chat_messages (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    channel_id uuid NOT NULL REFERENCES chat_channels(id) ON DELETE CASCADE,
    sender_id uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
    message_type message_type NOT NULL DEFAULT 'text',
    content text NOT NULL,
    metadata jsonb,
    created_at timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------
-- INDEXES
-- ---------------------------------------------------------
CREATE INDEX idx_chat_messages_channel ON chat_messages(channel_id, created_at DESC);

-- ---------------------------------------------------------
-- ROW-LEVEL SECURITY & POLICIES
-- ---------------------------------------------------------
ALTER TABLE chat_channels ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_messages ENABLE ROW LEVEL SECURITY;

-- chat_channels Policies
CREATE POLICY "Allow booking participants or admins to view chat channels" ON chat_channels
    FOR SELECT TO authenticated USING (
        is_admin() OR 
        EXISTS (SELECT 1 FROM bookings b WHERE b.id = booking_id AND (b.customer_id = (select auth.uid()) OR b.craftsman_id = (select auth.uid())))
    );

-- chat_messages Policies
CREATE POLICY "Allow booking participants or admins to view messages" ON chat_messages
    FOR SELECT TO authenticated USING (
        is_admin() OR 
        EXISTS (
            SELECT 1 FROM chat_channels cc 
            JOIN bookings b ON b.id = cc.booking_id 
            WHERE cc.id = channel_id AND (b.customer_id = (select auth.uid()) OR b.craftsman_id = (select auth.uid()))
        )
    );

CREATE POLICY "Allow booking participants to insert messages" ON chat_messages
    FOR INSERT TO authenticated WITH CHECK (
        (select auth.uid()) = sender_id AND 
        EXISTS (
            SELECT 1 FROM chat_channels cc 
            JOIN bookings b ON b.id = cc.booking_id 
            WHERE cc.id = channel_id AND (b.customer_id = (select auth.uid()) OR b.craftsman_id = (select auth.uid()))
        )
    );
