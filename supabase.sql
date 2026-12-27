-- Suivi des révisions — schéma Supabase
-- À exécuter une seule fois dans : Supabase > SQL Editor > New query > Run

create table if not exists public.revision_state (
  room_code text primary key check (char_length(room_code) between 3 and 60),
  checked jsonb not null default '[]'::jsonb,
  targets jsonb not null default '{}'::jsonb,
  revision bigint not null default 1,
  updated_at timestamptz not null default now()
);

-- Aucun accès direct à la table : uniquement les deux fonctions ci-dessous.
alter table public.revision_state enable row level security;
revoke all on public.revision_state from anon, authenticated;

-- Lecture d'une salle par son code
create or replace function public.get_revision_state(p_code text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v jsonb;
begin
  select to_jsonb(t) into v from public.revision_state t where t.room_code = p_code;
  return v;
end;
$$;

-- Écriture avec contrôle de concurrence :
-- p_expected_revision doit correspondre à la révision lue ; sinon rien n'est écrit
-- et la fonction renvoie la ligne actuelle (l'appli réessaie alors avec le bon numéro).
create or replace function public.save_revision_state(
  p_code text,
  p_checked jsonb,
  p_targets jsonb,
  p_expected_revision bigint
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v jsonb;
begin
  insert into public.revision_state (room_code, checked, targets, revision, updated_at)
  values (p_code, p_checked, p_targets, 1, now())
  on conflict (room_code) do update
    set checked = excluded.checked,
        targets = excluded.targets,
        revision = public.revision_state.revision + 1,
        updated_at = now()
    where public.revision_state.revision = p_expected_revision;

  select to_jsonb(t) into v from public.revision_state t where t.room_code = p_code;
  return v;
end;
$$;

revoke all on function public.get_revision_state(text) from public;
grant execute on function public.get_revision_state(text) to anon;

revoke all on function public.save_revision_state(text, jsonb, jsonb, bigint) from public;
grant execute on function public.save_revision_state(text, jsonb, jsonb, bigint) to anon;
