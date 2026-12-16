
-- TennisBook: Firebase Push Notifications
-- Existing users, bookings, payments, and notifications are preserved.

-- 1. Store FCM tokens for each authenticated user.
CREATE TABLE IF NOT EXISTS public.device_tokens (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id)
        ON DELETE CASCADE,
    token TEXT NOT NULL UNIQUE,
    platform TEXT NOT NULL DEFAULT 'android',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.device_tokens ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users manage own device tokens"
ON public.device_tokens;

CREATE POLICY "Users manage own device tokens"
ON public.device_tokens
FOR ALL
TO authenticated
USING (user_id = (SELECT auth.uid()))
WITH CHECK (user_id = (SELECT auth.uid()));

CREATE INDEX IF NOT EXISTS idx_device_tokens_user
ON public.device_tokens(user_id);


-- 2. Create an in-app notification when booking status changes.
CREATE OR REPLACE FUNCTION public.notify_booking_status_change()
RETURNS TRIGGER
LANGUAGE PLPGSQL
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    IF NEW.status IS DISTINCT FROM OLD.status
       AND NEW.status IN ('approved', 'rejected') THEN

        INSERT INTO public.notifications (
            user_id,
            title,
            message
        )
        VALUES (
            NEW.customer_id,
            CASE
                WHEN NEW.status = 'approved'
                    THEN 'Booking Disetujui'
                ELSE 'Booking Ditolak'
            END,
            CASE
                WHEN NEW.status = 'approved'
                    THEN 'Booking kamu telah disetujui.'
                ELSE 'Booking kamu ditolak. Silakan periksa detail booking.'
            END
        );
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trigger_booking_notification
ON public.bookings;

CREATE TRIGGER trigger_booking_notification
AFTER UPDATE OF status ON public.bookings
FOR EACH ROW
EXECUTE FUNCTION public.notify_booking_status_change();


-- 3. Create an in-app notification when payment is verified or rejected.
CREATE OR REPLACE FUNCTION public.notify_payment_status_change()
RETURNS TRIGGER
LANGUAGE PLPGSQL
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    target_customer UUID;
BEGIN
    IF NEW.status IS DISTINCT FROM OLD.status
       AND NEW.status IN ('paid', 'rejected') THEN

        SELECT customer_id
        INTO target_customer
        FROM public.bookings
        WHERE id = NEW.booking_id;

        IF target_customer IS NOT NULL THEN
            INSERT INTO public.notifications (
                user_id,
                title,
                message
            )
            VALUES (
                target_customer,
                CASE
                    WHEN NEW.status = 'paid'
                        THEN 'Pembayaran Terverifikasi'
                    ELSE 'Pembayaran Ditolak'
                END,
                CASE
                    WHEN NEW.status = 'paid'
                        THEN 'Pembayaran booking kamu telah diverifikasi.'
                    ELSE 'Bukti pembayaran kamu ditolak. Silakan periksa kembali.'
                END
            );
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trigger_payment_notification
ON public.payments;

CREATE TRIGGER trigger_payment_notification
AFTER UPDATE OF status ON public.payments
FOR EACH ROW
EXECUTE FUNCTION public.notify_payment_status_change();
