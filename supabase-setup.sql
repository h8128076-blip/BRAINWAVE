-- =====================================================================
-- Brainwave : configuration de la synchronisation entre appareils
-- A coller dans Supabase -> SQL Editor -> New query -> Run.
-- Peut être relancé sans danger (ne supprime aucune donnée).
-- =====================================================================

-- 1) Tables ------------------------------------------------------------
create table if not exists public.memo_sync (
  code       text primary key check (code ~ '^[A-Z]{3}[0-9]{4}$'),  -- ex. ABC1234
  data       jsonb not null,                                          -- notes, dossiers, flashcards, corbeille, QRM
  rev        integer not null default 1,                              -- numéro de version (détecte les conflits)
  updated_at timestamptz not null default now()
);

create table if not exists public.memo_sync_hits (                    -- anti-abus : compte les appels par adresse IP
  id  bigserial primary key,
  ip  text not null,
  at  timestamptz not null default now()
);
create index if not exists memo_sync_hits_ip_at_idx on public.memo_sync_hits (ip, at);

-- 2) Sécurité : la clé publique ne peut PAS lire/écrire les tables directement.
--    Seules les deux fonctions ci-dessous (qui exigent un code valide) sont autorisées.
alter table public.memo_sync      enable row level security;
alter table public.memo_sync_hits enable row level security;
revoke all on public.memo_sync, public.memo_sync_hits from anon, authenticated;

-- 3) Limite d'appels : 120 par minute et par adresse IP -------------------
create or replace function public.memo_throttle()
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  v_ip text;
  n    integer;
begin
  begin
    v_ip := split_part(coalesce(current_setting('request.headers', true)::json ->> 'x-forwarded-for', ''), ',', 1);
  exception when others then
    v_ip := '';
  end;
  v_ip := coalesce(nullif(trim(v_ip), ''), 'inconnu');

  delete from public.memo_sync_hits where at < now() - interval '10 minutes';
  select count(*) into n from public.memo_sync_hits where ip = v_ip and at > now() - interval '1 minute';
  if n >= 120 then
    return false;
  end if;
  insert into public.memo_sync_hits (ip) values (v_ip);
  return true;
end;
$$;

-- 4) Lecture : renvoie les données du code et leur numéro de version ------
create or replace function public.sync_pull(p_code text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  r public.memo_sync;
begin
  if p_code is null or p_code !~ '^[A-Z]{3}[0-9]{4}$' then
    return jsonb_build_object('error', 'bad_code');
  end if;
  if not public.memo_throttle() then
    return jsonb_build_object('error', 'too_many');
  end if;

  select * into r from public.memo_sync where code = p_code;
  if not found then
    return jsonb_build_object('data', null::jsonb, 'rev', 0);       -- code encore vide : première synchro
  end if;
  return jsonb_build_object('data', r.data, 'rev', r.rev);
end;
$$;

-- 5) Écriture : enregistre si personne n'a modifié entre-temps -----------
create or replace function public.sync_push(p_code text, p_data jsonb, p_base integer)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  cur  integer;
  base integer := coalesce(p_base, 0);
begin
  if p_code is null or p_code !~ '^[A-Z]{3}[0-9]{4}$' then
    return jsonb_build_object('error', 'bad_code');
  end if;
  if not public.memo_throttle() then
    return jsonb_build_object('error', 'too_many');
  end if;
  if p_data is null or octet_length(p_data::text) > 8000000 then   -- 8 Mo maximum
    return jsonb_build_object('error', 'too_big');
  end if;

  select rev into cur from public.memo_sync where code = p_code for update;

  if not found then                                                  -- premier envoi pour ce code
    if base <> 0 then
      return jsonb_build_object('conflict', true);
    end if;
    insert into public.memo_sync (code, data, rev) values (p_code, p_data, 1)
      on conflict (code) do nothing;
    if not found then
      return jsonb_build_object('conflict', true);
    end if;
    return jsonb_build_object('rev', 1);
  end if;

  if cur <> base then                                                -- un autre appareil a écrit entre-temps
    return jsonb_build_object('conflict', true);
  end if;

  update public.memo_sync
     set data = p_data, rev = cur + 1, updated_at = now()
   where code = p_code;
  return jsonb_build_object('rev', cur + 1);
end;
$$;

-- 6) Droits : seules sync_pull et sync_push sont appelables depuis l'appli --
revoke all on function public.memo_throttle()                       from public, anon, authenticated;
revoke all on function public.sync_pull(text)                       from public;
revoke all on function public.sync_push(text, jsonb, integer)       from public;
grant execute on function public.sync_pull(text)                    to anon, authenticated;
grant execute on function public.sync_push(text, jsonb, integer)    to anon, authenticated;

-- 7) Recharge l'API pour qu'elle voie les nouvelles fonctions
notify pgrst, 'reload schema';
