-- SUPABASE_PAYMENT_MODULE.sql

-- 1. Add price column to doctor_availability
ALTER TABLE doctor_availability
ADD COLUMN IF NOT EXISTS price NUMERIC DEFAULT 0;

-- 2. Add payment fields to appointments
ALTER TABLE appointments
ADD COLUMN IF NOT EXISTS price NUMERIC DEFAULT 0,
ADD COLUMN IF NOT EXISTS payment_status TEXT DEFAULT 'Pending Payment', -- 'Pending Payment', 'Approved', 'Rejected'
ADD COLUMN IF NOT EXISTS payment_screenshot_path TEXT;

-- 3. We will reuse the "complaint_attachments" storage bucket for payment screenshots.
-- Ensure the bucket exists (this was likely created before, but good to ensure).
INSERT INTO storage.buckets (id, name, public)
VALUES ('complaint_attachments', 'complaint_attachments', true)
ON CONFLICT (id) DO NOTHING;

-- Optionally, if you want a separate bucket just for payments, you can create one:
-- INSERT INTO storage.buckets (id, name, public) VALUES ('payment_receipts', 'payment_receipts', true) ON CONFLICT (id) DO NOTHING;
-- (We'll use complaint_attachments for simplicity since the app already has services for it).
