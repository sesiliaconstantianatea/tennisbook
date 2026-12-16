
-- Add GPS coordinates to venues.
-- Existing venue data is preserved.

ALTER TABLE public.venues
ADD COLUMN IF NOT EXISTS latitude DOUBLE PRECISION,
ADD COLUMN IF NOT EXISTS longitude DOUBLE PRECISION;

-- Validate coordinate ranges when values are provided.
ALTER TABLE public.venues
DROP CONSTRAINT IF EXISTS venues_coordinates_valid;

ALTER TABLE public.venues
ADD CONSTRAINT venues_coordinates_valid
CHECK (
  (latitude IS NULL OR latitude BETWEEN -90 AND 90)
  AND
  (longitude IS NULL OR longitude BETWEEN -180 AND 180)
);
