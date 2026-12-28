-- Migration 004: Egote Live Spaces, Members, World Objects & Events

CREATE TABLE IF NOT EXISTS live_spaces (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('private', 'community', 'simulation')),
    project_id UUID,
    settings JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS live_space_members (
    space_id UUID REFERENCES live_spaces(id) ON DELETE CASCADE,
    user_id UUID NOT NULL,
    role TEXT NOT NULL DEFAULT 'member',
    permissions JSONB DEFAULT '{}'::jsonb,
    joined_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    PRIMARY KEY (space_id, user_id)
);

CREATE TABLE IF NOT EXISTS world_objects (
    id TEXT PRIMARY KEY,
    space_id UUID REFERENCES live_spaces(id) ON DELETE CASCADE,
    type TEXT NOT NULL,
    position JSONB DEFAULT '{"x": 0.0, "y": 0.0, "z": 0.0}'::jsonb,
    state JSONB DEFAULT '{}'::jsonb,
    version INT DEFAULT 1,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS live_events (
    id TEXT PRIMARY KEY,
    space_id UUID REFERENCES live_spaces(id) ON DELETE CASCADE,
    actor_id TEXT NOT NULL,
    event_type TEXT NOT NULL,
    payload JSONB DEFAULT '{}'::jsonb,
    occurred_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_live_space_members_user ON live_space_members(user_id);
CREATE INDEX IF NOT EXISTS idx_world_objects_space ON world_objects(space_id);
CREATE INDEX IF NOT EXISTS idx_live_events_space ON live_events(space_id);
