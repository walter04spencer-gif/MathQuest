-- Migration Script for MathQuest Leaderboard
-- Run this in your Supabase SQL Editor

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE IF NOT EXISTS public.players (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  username TEXT NOT NULL,
  total_xp BIGINT DEFAULT 0,
  level INT DEFAULT 1,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE public.players ENABLE ROW LEVEL SECURITY;

-- Allow anonymous reads for the leaderboard
CREATE POLICY "Allow public read access to players" 
ON public.players
FOR SELECT 
USING (true);

-- Allow anonymous inserts (for new players)
CREATE POLICY "Allow public insert to players" 
ON public.players
FOR INSERT 
WITH CHECK (true);

-- Allow anonymous updates (for updating XP)
-- Note: In a real prod app with Auth, you'd restrict this to auth.uid() == id
CREATE POLICY "Allow public update to players" 
ON public.players
FOR UPDATE 
USING (true);

-- Create an index to quickly order players by XP descending
CREATE INDEX IF NOT EXISTS players_xp_idx ON public.players (total_xp DESC);

-- Automatic updated_at trigger logic
CREATE OR REPLACE FUNCTION update_modified_column()   
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;   
END;
$$ language 'plpgsql';

CREATE TRIGGER update_player_modtime
BEFORE UPDATE ON public.players
FOR EACH ROW
EXECUTE FUNCTION update_modified_column();
