-- Migration 005: Row Level Security (RLS) & Security Policies for Egote Live

-- Enable RLS on all live tables
ALTER TABLE live_spaces ENABLE ROW LEVEL SECURITY;
ALTER TABLE live_space_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE world_objects ENABLE ROW LEVEL SECURITY;
ALTER TABLE live_events ENABLE ROW LEVEL SECURITY;

-- Helper function to check if current authenticated user is a member of a space
CREATE OR REPLACE FUNCTION auth.is_space_member(target_space_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM live_space_members
    WHERE space_id = target_space_id
      AND user_id = auth.uid()
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Policies for live_spaces
CREATE POLICY "Members can view their live spaces"
    ON live_spaces FOR SELECT
    USING (auth.is_space_member(id) OR type = 'community');

-- Policies for live_space_members
CREATE POLICY "Members can view space members"
    ON live_space_members FOR SELECT
    USING (auth.is_space_member(space_id));

-- Policies for world_objects
CREATE POLICY "Space members can view world objects"
    ON world_objects FOR SELECT
    USING (auth.is_space_member(space_id));

CREATE POLICY "Space members can modify world objects"
    ON world_objects FOR ALL
    USING (auth.is_space_member(space_id))
    WITH CHECK (auth.is_space_member(space_id));

-- Policies for live_events
CREATE POLICY "Space members can view live events"
    ON live_events FOR SELECT
    USING (auth.is_space_member(space_id));

CREATE POLICY "Space members can insert live events"
    ON live_events FOR INSERT
    WITH CHECK (auth.is_space_member(space_id));
