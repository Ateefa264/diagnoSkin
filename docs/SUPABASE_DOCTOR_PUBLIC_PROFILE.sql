-- Public doctor profile + aggregated ratings (run once in Supabase SQL Editor)
-- Patients cannot read other patients' appointment rows under RLS; this SECURITY DEFINER
-- function returns safe, aggregated data for the doctor search / profile UI.

alter table public.profiles add column if not exists years_of_practice integer;

alter table public.appointments add column if not exists rating_comment text;

drop function if exists public.get_doctor_public_profile(uuid);

create or replace function public.get_doctor_public_profile(p_doctor_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  rec record;
  v_avg numeric := 0;
  v_cnt int := 0;
  v_reviews jsonb := '[]'::jsonb;
  v_years int;
begin
  select * into rec from public.profiles
  where id = p_doctor_id
    and lower(trim(coalesce(role, ''))) = 'doctor';
  if not found then
    return jsonb_build_object('found', false);
  end if;

  v_years := coalesce(
    rec.years_of_practice,
    greatest(
      0,
      extract(year from age(current_date, (rec.created_at at time zone 'utc')::date))::int
    )
  );

  select coalesce(avg(rating)::numeric(10,2), 0), count(*)::int
  into v_avg, v_cnt
  from public.appointments
  where doctor_id = p_doctor_id and status = 'Completed' and rating is not null;

  select coalesce(jsonb_agg(x.obj), '[]'::jsonb)
  into v_reviews
  from (
    select jsonb_build_object(
      'stars', a.rating,
      'comment', nullif(trim(a.rating_comment), ''),
      'date', a.updated_at
    ) as obj
    from public.appointments a
    where a.doctor_id = p_doctor_id
      and a.status = 'Completed'
      and a.rating is not null
    order by a.updated_at desc
    limit 25
  ) x;

  return jsonb_build_object(
    'found', true,
    'profile', jsonb_build_object(
      'id', rec.id,
      'full_name', rec.full_name,
      'specialization', rec.specialization,
      'avatar_url', rec.avatar_url,
      'email', rec.email,
      'phone', rec.phone,
      'years_of_practice', v_years
    ),
    'average_rating', v_avg,
    'rating_count', v_cnt,
    'reviews', v_reviews
  );
end;
$$;

grant execute on function public.get_doctor_public_profile(uuid) to authenticated;
grant execute on function public.get_doctor_public_profile(uuid) to anon;
