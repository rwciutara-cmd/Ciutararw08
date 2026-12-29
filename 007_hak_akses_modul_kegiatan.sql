-- WARGA RW 08: penyelarasan hak akses modul kegiatan.
-- Jalankan setelah migration 006. Admin Keuangan dan Dokumentasi tidak diberi hak
-- mengubah metadata kegiatan; mereka hanya mendapat fungsi sesuai bidangnya.

create or replace function public.can_manage_activities() returns boolean
language sql stable security definer set search_path=public as $$
 select is_member() and (
   has_role('super_owner') or has_role('admin_rw')
   or has_role('admin_dkm') or has_role('admin_pemuda')
 )
$$;

-- Admin dokumentasi tetap dapat membaca foto pada kegiatan yang dipublikasikan
-- dan mengunggah/menghapus foto sesuai policy activity_photos serta storage.
grant execute on function public.can_manage_activities() to anon, authenticated;
