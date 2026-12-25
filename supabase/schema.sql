-- Run once in a new Supabase project as the database owner.
create table public.admins(user_id uuid primary key references auth.users(id) on delete cascade);
create table public.applications(
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null default '', bio text not null default '', job text not null default '', country text not null default '', website text not null default '', consent boolean not null default false,
 slug text unique not null, status text not null default 'submitted' check(status in ('submitted','review','changes_required','approved','published','unpublished','rejected')),
 payment text not null default 'pending' check(payment in ('pending','verified','not_required','refunded')), amount numeric(12,2) check(amount>=0), reference text not null default '', notes text not null default '', indexing text not null default '', updated_at timestamptz not null default now()
);
-- Only approved public fields are copied here; private payment and account data stay in applications.
create table public.published_profiles(slug text primary key, full_name text not null,bio text not null,job text not null,country text not null,website text not null,updated_at timestamptz not null default now());
alter table public.admins enable row level security;
alter table public.applications enable row level security;
alter table public.published_profiles enable row level security;
create function public.is_admin() returns boolean language sql stable security definer set search_path='' as $$select exists(select 1 from public.admins where user_id=auth.uid())$$;
revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to authenticated;
create policy own_or_admin on public.applications for select to authenticated using (id=auth.uid() or public.is_admin());
create policy public_profiles on public.published_profiles for select to anon,authenticated using(true);
-- No direct writes from the browser. Mutations use the functions below.
revoke all on public.admins,public.applications,public.published_profiles from anon,authenticated;
grant select on public.applications to authenticated;
grant select on public.published_profiles to anon,authenticated;
create function public.submit_application(p_name text,p_bio text,p_job text,p_country text,p_website text,p_consent boolean) returns void language plpgsql security definer set search_path='' as $$
declare uid uuid:=auth.uid();
begin
 if uid is null then raise exception 'Login required'; end if;
 if coalesce(length(trim(p_name)),0) not between 1 and 250 or coalesce(length(trim(p_bio)),0) not between 1 and 10000 or not coalesce(p_consent,false) then raise exception 'Name, biography and consent required'; end if;
 if length(coalesce(p_job,''))>250 or length(coalesce(p_country,''))>250 or length(coalesce(p_website,''))>250 or (coalesce(p_website,'')<>'' and p_website !~ '^https?://[^[:space:]]+$') then raise exception 'Invalid fields'; end if;
 if exists(select 1 from public.applications where id=uid and status not in ('changes_required','rejected','submitted','unpublished')) then raise exception 'Contact admin to reopen application'; end if;
 insert into public.applications(id,full_name,bio,job,country,website,consent,slug) values(uid,trim(p_name),trim(p_bio),coalesce(p_job,''),coalesce(p_country,''),coalesce(p_website,''),true,'mdi-'||uid::text)
 on conflict(id) do update set full_name=excluded.full_name,bio=excluded.bio,job=excluded.job,country=excluded.country,website=excluded.website,consent=true,status='submitted',updated_at=now();
end $$;
create function public.admin_update(p_id uuid,p_status text,p_payment text,p_amount numeric,p_reference text,p_notes text,p_indexing text) returns void language plpgsql security definer set search_path='' as $$
declare a public.applications;
begin
 if not public.is_admin() then raise exception 'Admin required'; end if;
 select * into a from public.applications where id=p_id for update;
 if not found then raise exception 'Application not found'; end if;
 if p_status='published' and (not a.consent or p_payment not in ('verified','not_required') or a.status not in ('approved','published')) then raise exception 'Approve first, confirm consent and payment'; end if;
 if length(coalesce(p_reference,''))>500 or length(coalesce(p_notes,''))>2000 or length(coalesce(p_indexing,''))>1000 then raise exception 'Text too long'; end if;
 update public.applications set status=p_status,payment=p_payment,amount=p_amount,reference=coalesce(p_reference,''),notes=coalesce(p_notes,''),indexing=coalesce(p_indexing,''),updated_at=now() where id=p_id;
 if p_status='published' then
 insert into public.published_profiles(slug,full_name,bio,job,country,website) values(a.slug,a.full_name,a.bio,a.job,a.country,a.website) on conflict(slug) do update set full_name=excluded.full_name,bio=excluded.bio,job=excluded.job,country=excluded.country,website=excluded.website,updated_at=now();
 else delete from public.published_profiles where slug=a.slug; end if;
end $$;
revoke all on function public.submit_application(text,text,text,text,text,boolean) from public;
revoke all on function public.admin_update(uuid,text,text,numeric,text,text,text) from public;
grant execute on function public.submit_application(text,text,text,text,text,boolean) to authenticated;
grant execute on function public.admin_update(uuid,text,text,numeric,text,text,text) to authenticated;
