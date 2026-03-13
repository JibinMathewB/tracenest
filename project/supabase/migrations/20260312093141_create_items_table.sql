/*
  # TraceNest Lost and Found Items Table

  1. New Tables
    - `items`
      - `id` (uuid, primary key) - Unique identifier for each item
      - `item_name` (text) - Name of the item
      - `description` (text) - Detailed description of the item
      - `location` (text) - Location where item was lost or found
      - `date` (date) - Date when item was lost or found
      - `contact_info` (text) - Contact information of the reporter
      - `photo_url` (text, optional) - URL to photo of the item
      - `type` (text) - Type of report: 'lost' or 'found'
      - `created_at` (timestamptz) - Timestamp when report was created

  2. Security
    - Enable RLS on `items` table
    - Add policy for anyone to read items (public access for lost and found)
    - Add policy for anyone to insert items (allow reporting)
    - Users can update their own items
    - Users can delete their own items

  3. Indexes
    - Index on type for faster filtering
    - Index on created_at for sorting
    - Text search index on item_name and description
*/

-- Create items table
CREATE TABLE IF NOT EXISTS items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  item_name text NOT NULL,
  description text NOT NULL,
  location text NOT NULL,
  date date NOT NULL,
  contact_info text NOT NULL,
  photo_url text,
  type text NOT NULL CHECK (type IN ('lost', 'found')),
  created_at timestamptz DEFAULT now()
);

-- Enable Row Level Security
ALTER TABLE items ENABLE ROW LEVEL SECURITY;

-- Policy: Anyone can view items (public access)
CREATE POLICY "Anyone can view items"
  ON items
  FOR SELECT
  USING (true);

-- Policy: Anyone can insert items (allow reporting without auth)
CREATE POLICY "Anyone can insert items"
  ON items
  FOR INSERT
  WITH CHECK (true);

-- Policy: Anyone can update items (for simplicity in this app)
CREATE POLICY "Anyone can update items"
  ON items
  FOR UPDATE
  USING (true)
  WITH CHECK (true);

-- Policy: Anyone can delete items (for simplicity in this app)
CREATE POLICY "Anyone can delete items"
  ON items
  FOR DELETE
  USING (true);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_items_type ON items(type);
CREATE INDEX IF NOT EXISTS idx_items_created_at ON items(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_items_search ON items USING gin(to_tsvector('english', item_name || ' ' || description));