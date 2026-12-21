-- =====================================================================
--  Base de datos de confirmaciones · Boda Antonio & Yessimar
--  Pega TODO este archivo en Supabase → SQL Editor → New query → Run
--
--  ANTES de ejecutarlo: cambia TU_CORREO@gmail.com (aparece 2 veces abajo)
--  por el correo con el que vas a entrar a la lista de invitados.
-- =====================================================================

-- 1) Tabla donde se guardan las confirmaciones
create table if not exists public.confirmaciones (
  id         bigint generated always as identity primary key,
  nombre     text not null check (char_length(nombre)   between 1 and 60),
  apellido   text not null check (char_length(apellido) between 1 and 60),
  telefono   text not null unique check (telefono ~ '^\+?[0-9]{7,15}$'),   -- un teléfono no puede confirmar dos veces
  creado_en  timestamptz not null default now()
);

-- 2) Seguridad: nadie puede leer la lista, salvo tú
alter table public.confirmaciones enable row level security;

drop policy if exists "Invitados pueden confirmar" on public.confirmaciones;
drop policy if exists "Solo los novios pueden ver"  on public.confirmaciones;
drop policy if exists "Solo los novios pueden borrar" on public.confirmaciones;

-- Los invitados (desde la invitación) SOLO pueden agregar su confirmación
create policy "Invitados pueden confirmar"
  on public.confirmaciones for insert
  to anon, authenticated
  with check (true);

-- Solo tu cuenta puede ver la lista
create policy "Solo los novios pueden ver"
  on public.confirmaciones for select
  to authenticated
  using ( lower(auth.jwt() ->> 'email') = lower('TU_CORREO@gmail.com') );

-- Solo tu cuenta puede borrar una confirmación equivocada
create policy "Solo los novios pueden borrar"
  on public.confirmaciones for delete
  to authenticated
  using ( lower(auth.jwt() ->> 'email') = lower('TU_CORREO@gmail.com') );

grant insert on public.confirmaciones to anon, authenticated;
grant select, delete on public.confirmaciones to authenticated;
