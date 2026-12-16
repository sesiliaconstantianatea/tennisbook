
-- =====================================================
-- TENNISBOOK: ADMIN MANAGEMENT
-- =====================================================

-- 1. Admin mengubah role pengguna
CREATE OR REPLACE FUNCTION public.admin_set_user_role(
  p_target_user_id UUID,
  p_new_role TEXT
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Akses ditolak: hanya Admin yang dapat mengubah role.';
  END IF;

  IF p_new_role NOT IN ('customer', 'manager', 'admin') THEN
    RAISE EXCEPTION 'Role tidak valid.';
  END IF;

  UPDATE public.profiles
  SET role = p_new_role,
      updated_at = NOW()
  WHERE id = p_target_user_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Profil pengguna tidak ditemukan.';
  END IF;
END;
$$;

-- 2. Admin menetapkan manager ke venue
CREATE OR REPLACE FUNCTION public.admin_assign_venue_manager(
  p_venue_id UUID,
  p_manager_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Akses ditolak: hanya Admin yang dapat menetapkan manager.';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.profiles
    WHERE id = p_manager_id
      AND role = 'manager'
  ) THEN
    RAISE EXCEPTION 'Pengguna harus memiliki role manager.';
  END IF;

  INSERT INTO public.venue_managers (venue_id, manager_id)
  VALUES (p_venue_id, p_manager_id)
  ON CONFLICT (venue_id, manager_id) DO NOTHING;
END;
$$;

-- 3. Admin menghapus penugasan manager
CREATE OR REPLACE FUNCTION public.admin_remove_venue_manager(
  p_venue_id UUID,
  p_manager_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Akses ditolak: hanya Admin yang dapat menghapus penugasan.';
  END IF;

  DELETE FROM public.venue_managers
  WHERE venue_id = p_venue_id
    AND manager_id = p_manager_id;
END;
$$;

-- 4. Batasi pemanggilan fungsi kepada pengguna terautentikasi
REVOKE ALL ON FUNCTION public.admin_set_user_role(UUID, TEXT)
FROM PUBLIC;

REVOKE ALL ON FUNCTION public.admin_assign_venue_manager(UUID, UUID)
FROM PUBLIC;

REVOKE ALL ON FUNCTION public.admin_remove_venue_manager(UUID, UUID)
FROM PUBLIC;

GRANT EXECUTE ON FUNCTION public.admin_set_user_role(UUID, TEXT)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.admin_assign_venue_manager(UUID, UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.admin_remove_venue_manager(UUID, UUID)
TO authenticated;
