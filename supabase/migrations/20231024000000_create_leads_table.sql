/*
# Create leads table for Mini CRM

## Query Description:
This operation creates the `leads` table to store client information, including their status, source, and notes. It also enables Row Level Security (RLS) to ensure users can only access their own leads.

## Metadata:
- Schema-Category: "Structural"
- Impact-Level: "Low"
- Requires-Backup: false
- Reversible: true

## Structure Details:
- Creates `leads` table with columns: id, name, email, source, status, notes, user_id, created_at.
- Adds foreign key constraint on user_id referencing auth.users.

## Security Implications:
- RLS Status: Enabled
- Policy Changes: Yes (Select, Insert, Update, Delete for authenticated users owning the row)
- Auth Requirements: Requires authenticated user.

## Performance Impact:
- Indexes: Primary key index on id.
- Triggers: None.
- Estimated Impact: Negligible.
*/

CREATE TABLE IF NOT EXISTS public.leads (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    email TEXT NOT NULL,
    source TEXT NOT NULL DEFAULT 'Web',
    status TEXT NOT NULL DEFAULT 'New',
    notes TEXT,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Enable Row Level Security
ALTER TABLE public.leads ENABLE ROW LEVEL SECURITY;

-- Create Policies
CREATE POLICY "Users can view their own leads"
    ON public.leads FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own leads"
    ON public.leads FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own leads"
    ON public.leads FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own leads"
    ON public.leads FOR DELETE
    USING (auth.uid() = user_id);
