-- Jadwal pelayanan warga yang dapat dikelola melalui Dashboard Admin.
create table if not exists service_schedules (
  id uuid primary key default gen_random_uuid(),
  service_name text not null check (length(trim(service_name)) between 3 and 120),
  day_label text not null check (day_label in ('Senin','Selasa','Rabu','Kamis','Jumat','Sabtu','Minggu','Sesuai Kesepakatan')),
  start_time time not null,
  end_time time not null,
  location text,
  notes text check (notes is null or length(notes) <= 1000),
  is_active boolean not null default true,
  sort_order int not null default 0 check (sort_order between 0 and 999),
  updated_at timestamptz not null default now(),
  updated_by uuid references profiles(id) on delete set null,
  check (end_time > start_time)
);
alter table service_schedules enable row level security;
revoke all on service_schedules from anon, authenticated;
grant select on service_schedules to anon, authenticated;
grant insert, update, delete on service_schedules to authenticated;
drop policy if exists service_schedules_public_read on service_schedules;
drop policy if exists service_schedules_admin_insert on service_schedules;
drop policy if exists service_schedules_admin_update on service_schedules;
drop policy if exists service_schedules_admin_delete on service_schedules;
create policy service_schedules_public_read on service_schedules for select to anon, authenticated using (is_active or is_rw());
create policy service_schedules_admin_insert on service_schedules for insert to authenticated
  with check (is_rw() and (updated_by is null or updated_by = auth.uid()));
create policy service_schedules_admin_update on service_schedules for update to authenticated
  using (is_rw()) with check (is_rw() and (updated_by is null or updated_by = auth.uid()));
create policy service_schedules_admin_delete on service_schedules for delete to authenticated
  using (is_rw());
