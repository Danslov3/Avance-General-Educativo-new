-- Avance General Educativo · Esquema inicial para Supabase
-- Ejecutar desde Supabase Dashboard > SQL Editor. No usar claves secret/service_role en el navegador.
create extension if not exists pgcrypto;

create type public.user_role as enum ('estudiante','docente','administrador');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  role public.user_role not null default 'estudiante',
  created_at timestamptz not null default now()
);

create table public.courses (
  id text primary key,
  title text not null,
  area text not null,
  description text not null default '',
  published boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.modules (
  id uuid primary key default gen_random_uuid(),
  course_id text not null references public.courses(id) on delete cascade,
  unit_number smallint not null check (unit_number between 1 and 6),
  title text not null,
  content jsonb not null default '{}'::jsonb,
  resource_urls text[] not null default '{}',
  published boolean not null default false,
  unique(course_id, unit_number)
);

create table public.enrollments (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  course_id text not null references public.courses(id) on delete cascade,
  enrolled_at timestamptz not null default now(),
  unique(student_id, course_id)
);

create table public.questions (
  id uuid primary key default gen_random_uuid(),
  module_id uuid not null references public.modules(id) on delete cascade,
  prompt text not null,
  options jsonb not null check (jsonb_typeof(options) = 'array' and jsonb_array_length(options) >= 2),
  answer_index smallint not null check (answer_index >= 0),
  explanation text not null default '',
  created_at timestamptz not null default now()
);

create table public.attempts (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  module_id uuid not null references public.modules(id) on delete cascade,
  score numeric(5,2) not null check (score between 0 and 100),
  total_questions smallint not null check (total_questions > 0),
  answers jsonb not null default '[]'::jsonb,
  submitted_at timestamptz not null default now()
);

create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  course_id text not null references public.courses(id) on delete cascade,
  teacher_id uuid not null references public.profiles(id),
  title text not null,
  instructions text not null,
  due_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.submissions (
  id uuid primary key default gen_random_uuid(),
  task_id uuid not null references public.tasks(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  response_text text not null default '',
  attachment_url text,
  grade numeric(5,2) check (grade between 0 and 100),
  feedback text not null default '',
  submitted_at timestamptz not null default now(),
  unique(task_id, student_id)
);

create table public.announcements (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.profiles(id),
  title text not null,
  body text not null,
  audience text not null default 'todos' check (audience in ('todos','estudiantes','docentes')),
  published boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.certificates (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  course_id text not null references public.courses(id) on delete cascade,
  certificate_code text not null unique default encode(gen_random_bytes(8),'hex'),
  issued_at timestamptz not null default now(),
  unique(student_id, course_id)
);

-- Crear perfil automáticamente; el rol siempre inicia como estudiante.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles(id, display_name, role)
  values (new.id, coalesce(new.raw_user_meta_data->>'display_name',''), 'estudiante')
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.courses enable row level security;
alter table public.modules enable row level security;
alter table public.enrollments enable row level security;
alter table public.questions enable row level security;
alter table public.attempts enable row level security;
alter table public.tasks enable row level security;
alter table public.submissions enable row level security;
alter table public.announcements enable row level security;
alter table public.certificates enable row level security;

create or replace function public.current_role()
returns public.user_role language sql stable security definer set search_path = public
as $$ select role from public.profiles where id = auth.uid() $$;

create policy "profiles read self or admin" on public.profiles for select to authenticated
using (id = auth.uid() or public.current_role() = 'administrador');
-- Los perfiles no pueden cambiar su propio rol desde el cliente. Las modificaciones
-- de roles deben hacerse desde un entorno administrativo confiable.
create policy "profiles read self or admin" on public.profiles for select to authenticated
using (id = auth.uid() or public.current_role() = 'administrador');
create policy "courses published read" on public.courses for select to anon, authenticated
using (published or public.current_role() in ('docente','administrador'));
create policy "course managers write" on public.courses for all to authenticated
using (public.current_role() in ('docente','administrador'))
with check (public.current_role() in ('docente','administrador'));
create policy "modules published read" on public.modules for select to anon, authenticated
using (published or public.current_role() in ('docente','administrador'));
create policy "module managers write" on public.modules for all to authenticated
using (public.current_role() in ('docente','administrador'))
with check (public.current_role() in ('docente','administrador'));
create policy "enrollment own read" on public.enrollments for select to authenticated
using (student_id = auth.uid() or public.current_role() in ('docente','administrador'));
create policy "student enroll self" on public.enrollments for insert to authenticated
with check (student_id = auth.uid() and public.current_role() = 'estudiante');
-- No exponer answer_index al navegador del estudiante. La corrección debe realizarse
-- mediante una función/Edge Function confiable que devuelva solo la puntuación y feedback.
create policy "question staff read" on public.questions for select to authenticated
using (public.current_role() in ('docente','administrador'));
create policy "question managers write" on public.questions for all to authenticated
using (public.current_role() in ('docente','administrador'))
with check (public.current_role() in ('docente','administrador'));
create policy "attempts own read" on public.attempts for select to authenticated
using (student_id=auth.uid() or public.current_role() in ('docente','administrador'));
create policy "attempts own insert" on public.attempts for insert to authenticated
with check (student_id=auth.uid());
create policy "tasks enrolled read" on public.tasks for select to authenticated
using (public.current_role() in ('docente','administrador') or exists(select 1 from public.enrollments e where e.course_id=tasks.course_id and e.student_id=auth.uid()));
create policy "teachers manage tasks" on public.tasks for all to authenticated
using (public.current_role() in ('docente','administrador'))
with check (public.current_role() in ('docente','administrador'));
create policy "submissions own or teacher read" on public.submissions for select to authenticated
using (student_id=auth.uid() or public.current_role() in ('docente','administrador'));
create policy "students submit own" on public.submissions for insert to authenticated
with check (student_id=auth.uid());
create policy "teachers grade submissions" on public.submissions for update to authenticated
using (public.current_role() in ('docente','administrador'))
with check (public.current_role() in ('docente','administrador'));
create policy "announcements read published" on public.announcements for select to anon, authenticated
using (published or public.current_role() in ('docente','administrador'));
create policy "staff manage announcements" on public.announcements for all to authenticated
using (public.current_role() in ('docente','administrador'))
with check (public.current_role() in ('docente','administrador'));
create policy "certificates own read" on public.certificates for select to authenticated
using (student_id=auth.uid() or public.current_role() in ('docente','administrador'));
create policy "staff issue certificates" on public.certificates for insert to authenticated
with check (public.current_role() in ('docente','administrador'));

-- IMPORTANTE: asignar el rol docente/administrador manualmente desde un entorno confiable.
-- No permitir que un usuario cambie su propio rol desde el formulario público.
