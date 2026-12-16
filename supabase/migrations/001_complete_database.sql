
-- =====================================================
-- TENNISBOOK - COMPLETE DATABASE
-- Migration 001
-- =====================================================

CREATE EXTENSION IF NOT EXISTS btree_gist;

-- =====================================================
-- 1. PROFILES
-- =====================================================

CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id)
    ON DELETE CASCADE,
  full_name TEXT NOT NULL DEFAULT '',
  phone TEXT,
  role TEXT NOT NULL DEFAULT 'customer'
    CHECK (role IN ('customer', 'manager', 'admin')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =====================================================
-- 2. VENUES
-- Existing data is preserved
-- =====================================================

CREATE TABLE IF NOT EXISTS public.venues (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  address TEXT NOT NULL,
  description TEXT DEFAULT '',
  image_url TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =====================================================
-- 3. COURTS
-- Existing data is preserved
-- =====================================================

CREATE TABLE IF NOT EXISTS public.courts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  venue_id UUID NOT NULL REFERENCES public.venues(id)
    ON DELETE CASCADE,
  name TEXT NOT NULL,
  description TEXT DEFAULT '',
  price_per_hour NUMERIC(12, 2) NOT NULL DEFAULT 0,
  image_url TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =====================================================
-- 4. VENUE MANAGERS
-- =====================================================

CREATE TABLE IF NOT EXISTS public.venue_managers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  venue_id UUID NOT NULL REFERENCES public.venues(id)
    ON DELETE CASCADE,
  manager_id UUID NOT NULL REFERENCES public.profiles(id)
    ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (venue_id, manager_id)
);

-- =====================================================
-- 5. COURT SCHEDULES
-- =====================================================

CREATE TABLE IF NOT EXISTS public.court_schedules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  court_id UUID NOT NULL REFERENCES public.courts(id)
    ON DELETE CASCADE,
  schedule_date DATE NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  is_available BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT valid_schedule_time
    CHECK (end_time > start_time),

  CONSTRAINT unique_court_schedule
    UNIQUE (court_id, schedule_date, start_time)
);

-- =====================================================
-- 6. BOOKINGS
-- =====================================================

CREATE TABLE IF NOT EXISTS public.bookings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id UUID NOT NULL REFERENCES public.profiles(id),
  court_id UUID NOT NULL REFERENCES public.courts(id),
  booking_date DATE NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  duration_hours INTEGER NOT NULL
    CHECK (duration_hours IN (1, 2)),
  total_price NUMERIC(12, 2) NOT NULL
    CHECK (total_price >= 0),
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (
      status IN (
        'pending',
        'approved',
        'rejected',
        'cancelled',
        'completed'
      )
    ),
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  CONSTRAINT valid_booking_time
    CHECK (
      end_time > start_time
      AND end_time - start_time =
          duration_hours * INTERVAL '1 hour'
    )
);

-- Prevent overlapping bookings
-- Pending and approved bookings block the same time slot.

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'no_overlapping_bookings'
      AND conrelid = 'public.bookings'::regclass
  ) THEN
    ALTER TABLE public.bookings
      ADD CONSTRAINT no_overlapping_bookings
      EXCLUDE USING gist (
        court_id WITH =,
        (tsrange(
          booking_date + start_time,
          booking_date + end_time,
          '[)'
        )) WITH &&
      )
      WHERE (status IN ('pending', 'approved'));
  END IF;
END;
$$;

-- =====================================================
-- 7. PAYMENTS
-- =====================================================

CREATE TABLE IF NOT EXISTS public.payments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id UUID NOT NULL UNIQUE
    REFERENCES public.bookings(id) ON DELETE CASCADE,
  amount NUMERIC(12, 2) NOT NULL CHECK (amount >= 0),
  payment_method TEXT,
  payment_proof_url TEXT,
  status TEXT NOT NULL DEFAULT 'unpaid'
    CHECK (
      status IN (
        'unpaid',
        'awaiting_verification',
        'paid',
        'rejected'
      )
    ),
  verified_by UUID REFERENCES public.profiles(id),
  verified_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =====================================================
-- 8. NOTIFICATIONS
-- =====================================================

CREATE TABLE IF NOT EXISTS public.notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id)
    ON DELETE CASCADE,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =====================================================
-- 9. HELPER FUNCTIONS
-- =====================================================

CREATE OR REPLACE FUNCTION public.is_venue_manager(
  target_venue UUID
)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.venue_managers vm
    WHERE vm.venue_id = target_venue
      AND vm.manager_id = (SELECT auth.uid())
  );
$$;

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.profiles p
    WHERE p.id = (SELECT auth.uid())
      AND p.role = 'admin'
  );
$$;

-- =====================================================
-- 10. AUTOMATIC PROFILE CREATION
-- =====================================================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE PLPGSQL
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data ->> 'full_name', '')
  );

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE FUNCTION public.handle_new_user();

-- =====================================================
-- 11. ENABLE RLS
-- =====================================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.venues ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.courts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.venue_managers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.court_schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- 12. DROP OLD POLICIES
-- Allows this migration to replace existing policies.
-- =====================================================

DROP POLICY IF EXISTS "Users can view own profile"
ON public.profiles;

DROP POLICY IF EXISTS "Users can update own profile"
ON public.profiles;

DROP POLICY IF EXISTS "Public can view active venues"
ON public.venues;

DROP POLICY IF EXISTS "Managers can insert venues"
ON public.venues;

DROP POLICY IF EXISTS "Managers can update assigned venues"
ON public.venues;

DROP POLICY IF EXISTS "Admins can delete venues"
ON public.venues;

DROP POLICY IF EXISTS "Public can view active courts"
ON public.courts;

DROP POLICY IF EXISTS "Managers can insert courts"
ON public.courts;

DROP POLICY IF EXISTS "Managers can update courts"
ON public.courts;

DROP POLICY IF EXISTS "Managers can delete courts"
ON public.courts;

DROP POLICY IF EXISTS "Users can view their assignments"
ON public.venue_managers;

DROP POLICY IF EXISTS "Admins manage assignments"
ON public.venue_managers;

DROP POLICY IF EXISTS "Public can view available schedules"
ON public.court_schedules;

DROP POLICY IF EXISTS "Managers manage schedules"
ON public.court_schedules;

DROP POLICY IF EXISTS "Customers view own bookings"
ON public.bookings;

DROP POLICY IF EXISTS "Customers create own bookings"
ON public.bookings;

DROP POLICY IF EXISTS "Managers update assigned bookings"
ON public.bookings;

DROP POLICY IF EXISTS "Users view related payments"
ON public.payments;

DROP POLICY IF EXISTS "Customers submit payment proof"
ON public.payments;

DROP POLICY IF EXISTS "Managers verify payments"
ON public.payments;

DROP POLICY IF EXISTS "Users view own notifications"
ON public.notifications;

DROP POLICY IF EXISTS "Users update own notifications"
ON public.notifications;

DROP POLICY IF EXISTS "Authenticated users create notifications"
ON public.notifications;

-- =====================================================
-- 13. PROFILES POLICIES
-- =====================================================

CREATE POLICY "Users can view own profile"
ON public.profiles FOR SELECT
TO authenticated
USING (
  id = (SELECT auth.uid())
  OR public.is_admin()
);

CREATE POLICY "Users can update own profile"
ON public.profiles FOR UPDATE
TO authenticated
USING (id = (SELECT auth.uid()))
WITH CHECK (
  id = (SELECT auth.uid())
  AND role = (
    SELECT p.role
    FROM public.profiles p
    WHERE p.id = (SELECT auth.uid())
  )
);

-- =====================================================
-- 14. VENUES POLICIES
-- =====================================================

CREATE POLICY "Public can view active venues"
ON public.venues FOR SELECT
TO anon, authenticated
USING (
  is_active = TRUE
  OR public.is_venue_manager(id)
  OR public.is_admin()
);

CREATE POLICY "Managers can insert venues"
ON public.venues FOR INSERT
TO authenticated
WITH CHECK (public.is_admin());

CREATE POLICY "Managers can update assigned venues"
ON public.venues FOR UPDATE
TO authenticated
USING (
  public.is_venue_manager(id)
  OR public.is_admin()
)
WITH CHECK (
  public.is_venue_manager(id)
  OR public.is_admin()
);

CREATE POLICY "Admins can delete venues"
ON public.venues FOR DELETE
TO authenticated
USING (public.is_admin());

-- =====================================================
-- 15. COURTS POLICIES
-- =====================================================

CREATE POLICY "Public can view active courts"
ON public.courts FOR SELECT
TO anon, authenticated
USING (
  is_active = TRUE
  OR public.is_venue_manager(venue_id)
  OR public.is_admin()
);

CREATE POLICY "Managers can insert courts"
ON public.courts FOR INSERT
TO authenticated
WITH CHECK (
  public.is_venue_manager(venue_id)
  OR public.is_admin()
);

CREATE POLICY "Managers can update courts"
ON public.courts FOR UPDATE
TO authenticated
USING (
  public.is_venue_manager(venue_id)
  OR public.is_admin()
)
WITH CHECK (
  public.is_venue_manager(venue_id)
  OR public.is_admin()
);

CREATE POLICY "Managers can delete courts"
ON public.courts FOR DELETE
TO authenticated
USING (
  public.is_venue_manager(venue_id)
  OR public.is_admin()
);

-- =====================================================
-- 16. VENUE MANAGERS POLICIES
-- =====================================================

CREATE POLICY "Users can view their assignments"
ON public.venue_managers FOR SELECT
TO authenticated
USING (
  manager_id = (SELECT auth.uid())
  OR public.is_admin()
);

CREATE POLICY "Admins manage assignments"
ON public.venue_managers FOR ALL
TO authenticated
USING (public.is_admin())
WITH CHECK (public.is_admin());

-- =====================================================
-- 17. SCHEDULE POLICIES
-- =====================================================

CREATE POLICY "Public can view available schedules"
ON public.court_schedules FOR SELECT
TO anon, authenticated
USING (is_available = TRUE);

CREATE POLICY "Managers manage schedules"
ON public.court_schedules FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.courts c
    WHERE c.id = court_id
      AND public.is_venue_manager(c.venue_id)
  )
  OR public.is_admin()
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.courts c
    WHERE c.id = court_id
      AND public.is_venue_manager(c.venue_id)
  )
  OR public.is_admin()
);

-- =====================================================
-- 18. BOOKING POLICIES
-- =====================================================

CREATE POLICY "Customers view own bookings"
ON public.bookings FOR SELECT
TO authenticated
USING (
  customer_id = (SELECT auth.uid())
  OR EXISTS (
    SELECT 1
    FROM public.courts c
    WHERE c.id = court_id
      AND public.is_venue_manager(c.venue_id)
  )
  OR public.is_admin()
);

CREATE POLICY "Customers create own bookings"
ON public.bookings FOR INSERT
TO authenticated
WITH CHECK (
  customer_id = (SELECT auth.uid())
  AND status = 'pending'
);

CREATE POLICY "Managers update assigned bookings"
ON public.bookings FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.courts c
    WHERE c.id = court_id
      AND public.is_venue_manager(c.venue_id)
  )
  OR public.is_admin()
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.courts c
    WHERE c.id = court_id
      AND public.is_venue_manager(c.venue_id)
  )
  OR public.is_admin()
);

-- =====================================================
-- 19. PAYMENT POLICIES
-- =====================================================

CREATE POLICY "Users view related payments"
ON public.payments FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.bookings b
    WHERE b.id = booking_id
      AND (
        b.customer_id = (SELECT auth.uid())
        OR public.is_admin()
        OR EXISTS (
          SELECT 1
          FROM public.courts c
          WHERE c.id = b.court_id
            AND public.is_venue_manager(c.venue_id)
        )
      )
  )
);

CREATE POLICY "Customers submit payment proof"
ON public.payments FOR INSERT
TO authenticated
WITH CHECK (
  status = 'awaiting_verification'
  AND EXISTS (
    SELECT 1
    FROM public.bookings b
    WHERE b.id = booking_id
      AND b.customer_id = (SELECT auth.uid())
  )
);

CREATE POLICY "Managers verify payments"
ON public.payments FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.bookings b
    JOIN public.courts c ON c.id = b.court_id
    WHERE b.id = booking_id
      AND public.is_venue_manager(c.venue_id)
  )
  OR public.is_admin()
)
WITH CHECK (
  EXISTS (
    SELECT 1
    FROM public.bookings b
    JOIN public.courts c ON c.id = b.court_id
    WHERE b.id = booking_id
      AND public.is_venue_manager(c.venue_id)
  )
  OR public.is_admin()
);

-- =====================================================
-- 20. NOTIFICATION POLICIES
-- =====================================================

CREATE POLICY "Users view own notifications"
ON public.notifications FOR SELECT
TO authenticated
USING (
  user_id = (SELECT auth.uid())
  OR public.is_admin()
);

CREATE POLICY "Users update own notifications"
ON public.notifications FOR UPDATE
TO authenticated
USING (user_id = (SELECT auth.uid()))
WITH CHECK (user_id = (SELECT auth.uid()));

CREATE POLICY "Authenticated users create notifications"
ON public.notifications FOR INSERT
TO authenticated
WITH CHECK (public.is_admin());

-- =====================================================
-- 21. INDEXES
-- =====================================================

CREATE INDEX IF NOT EXISTS idx_courts_venue
ON public.courts(venue_id);

CREATE INDEX IF NOT EXISTS idx_schedules_court_date
ON public.court_schedules(court_id, schedule_date);

CREATE INDEX IF NOT EXISTS idx_bookings_customer
ON public.bookings(customer_id);

CREATE INDEX IF NOT EXISTS idx_bookings_court_date
ON public.bookings(court_id, booking_date);

CREATE INDEX IF NOT EXISTS idx_payments_booking
ON public.payments(booking_id);

CREATE INDEX IF NOT EXISTS idx_notifications_user
ON public.notifications(user_id, is_read);

-- =====================================================
-- END OF TENNISBOOK DATABASE MIGRATION
-- =====================================================
