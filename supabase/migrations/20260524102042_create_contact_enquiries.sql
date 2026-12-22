/*
  # Create contact_enquiries table

  1. New Tables
    - `contact_enquiries`
      - `id` (uuid, primary key, auto-generated)
      - `name` (text, required) — submitter's full name
      - `email` (text, required) — submitter's email address
      - `phone` (text, optional) — phone number
      - `company` (text, optional) — company or organisation
      - `project_type` (text, optional) — type of project enquiry
      - `message` (text, required) — the enquiry message body
      - `created_at` (timestamptz) — submission timestamp

  2. Security
    - Enable RLS on `contact_enquiries`
    - Allow anonymous INSERT so public website visitors can submit enquiries
    - No SELECT policy for anonymous users — data is private to authenticated admins

  3. Notes
    - This table is write-only for anonymous users (public form submissions)
    - Future authenticated admin views can add SELECT/DELETE policies as needed
*/

CREATE TABLE IF NOT EXISTS contact_enquiries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  email text NOT NULL,
  phone text,
  company text,
  project_type text,
  message text NOT NULL,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE contact_enquiries ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can submit an enquiry"
  ON contact_enquiries
  FOR INSERT
  TO anon
  WITH CHECK (
    name IS NOT NULL AND name <> '' AND
    email IS NOT NULL AND email <> '' AND
    message IS NOT NULL AND message <> ''
  );

-- Newer Supabase projects may not automatically grant table access to API roles.
-- Without this, anonymous inserts fail with "permission denied for table contact_enquiries".
-- RLS policies above still restrict what anon can actually insert.
GRANT INSERT ON public.contact_enquiries TO anon;
