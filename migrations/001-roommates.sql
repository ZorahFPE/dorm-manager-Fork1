-- Apply after the original supabase.sql. All changes commit together.
begin;

-- Preserve shared records when a former member deletes their login.
do $$
declare r record;
begin
 for r in select * from (values
 ('shopping_items','added_by'),('shopping_items','next_buyer'),('shopping_items','last_bought_by'),
 ('shopping_purchases','purchased_by'),('moving_items','assigned_to'),('expenses','paid_by'),
 ('announcements','created_by'),('suggestions','created_by'),('messages','created_by')
 ) as refs(tbl,col) loop
  execute format('alter table public.%I drop constraint %I, add foreign key (%I) references auth.users(id) on delete set null',r.tbl,r.tbl||'_'||r.col||'_fkey',r.col);
 end loop;
end $$;

-- Historical expenses stay log-only. New equal splits snapshot the roster.
alter table public.expenses add column if not exists split_equally boolean not null default false;
create table if not exists public.expense_shares (
 id uuid primary key default gen_random_uuid(),
 expense_id uuid not null references public.expenses on delete cascade,
 member_id uuid references auth.users on delete set null,
 cents bigint not null check(cents >= 0),
 settled boolean not null default false,
 unique(expense_id,member_id)
);
alter table public.expense_shares enable row level security;
revoke all on public.expense_shares from public,anon,authenticated;
grant select on public.expense_shares to authenticated;
drop policy if exists shares_read on public.expense_shares;
create policy shares_read on public.expense_shares for select to authenticated
using (exists(select 1 from public.expenses e where e.id=expense_id and public.is_household_member(e.household_id)));

create or replace function public.make_expense_shares() returns trigger language plpgsql
security definer set search_path='' as $$
declare n int; total bigint := (new.amount*100)::bigint;
begin
 if not new.split_equally then return new; end if;
 perform 1 from public.households where id=new.household_id for update;
 if not public.is_household_member(new.household_id) or not exists(select from public.household_members where household_id=new.household_id and user_id=new.paid_by)
 or total<=0 then raise exception 'Choose a current payer and a positive amount.'; end if;
 select count(*) into n from public.household_members where household_id=new.household_id;
 insert into public.expense_shares(expense_id,member_id,cents,settled)
 select new.id,user_id,total/n + (i <= total%n)::int,user_id=new.paid_by or total/n + (i <= total%n)::int=0
 from (select user_id,row_number() over(order by joined_at,user_id) i from public.household_members where household_id=new.household_id) m;
 return new;
end $$;
drop trigger if exists split_on_insert on public.expenses;
create trigger split_on_insert after insert on public.expenses for each row execute function public.make_expense_shares();

create or replace function public.protect_expense_split() returns trigger language plpgsql set search_path='' as $$
begin
 if new.household_id<>old.household_id or new.split_equally<>old.split_equally or
 (old.split_equally and (new.amount<>old.amount or (new.paid_by is distinct from old.paid_by and
 (new.paid_by is not null or exists(select from public.household_members where user_id=old.paid_by and household_id=old.household_id))))) then
 raise exception 'The roommates, payer and amount of an existing split cannot be changed.'; end if;
 return new;
end $$;
drop trigger if exists protect_split on public.expenses;
create trigger protect_split before update on public.expenses for each row execute function public.protect_expense_split();

-- Split bills can only be voided by their payer.
drop policy if exists protect_split_delete on public.expenses;
create policy protect_split_delete on public.expenses as restrictive for delete to authenticated
using (not split_equally or paid_by=auth.uid());

create or replace function public.record_repayment(share_id uuid) returns void language plpgsql
security definer set search_path='' as $$
begin
 update public.expense_shares s set settled=true from public.expenses e
 where s.id=share_id and e.id=s.expense_id and e.paid_by=auth.uid() and public.is_household_member(e.household_id);
 if not found then raise exception 'Only the current household payer can confirm this repayment.'; end if;
end $$;

-- Serialize joining with leaving/closing and invite-code rotation.
create or replace function public.join_household(invite_code_input text) returns uuid language plpgsql security definer set search_path='' as $$
declare hid uuid;
begin
 if auth.uid() is null then raise exception 'Sign in first.'; end if;
 select id into hid from public.households where invite_code=upper(trim(invite_code_input)) for update;
 if hid is null then raise exception 'Invite code not found.'; end if;
 insert into public.household_members(household_id,user_id,role) values(hid,auth.uid(),'member');
 return hid;
exception when unique_violation then raise exception 'You already belong to a household.';
end $$;

create or replace function public.manage_roommate(hid uuid, action text, target uuid)
returns void language plpgsql security definer set search_path='' as $$
declare me uuid:=auth.uid(); owner uuid;
begin
 select owner_id into owner from public.households where id=hid for update;
 if me is null or not public.is_household_member(hid) then raise exception 'Household membership required.'; end if;
 if not exists(select from public.household_members where household_id=hid and user_id=target) then raise exception 'That roommate is no longer a member.'; end if;
 case action
 when 'transfer' then
  if me<>owner or target=me then raise exception 'Only the owner can transfer to another roommate.'; end if;
  update public.households set owner_id=target where id=hid;
  update public.household_members set role=case when user_id=target then 'owner' else 'member' end where household_id=hid and user_id in(me,target);
  return;
 when 'close' then
  if me<>owner or target<>me or exists(select from public.household_members where household_id=hid and user_id<>me)
  then raise exception 'Transfer ownership before leaving a shared household.'; end if;
  delete from public.households where id=hid; return;
 when 'leave' then
  if me<>target or me=owner then raise exception 'An owner must transfer ownership or close an empty household first.'; end if;
 when 'remove' then
  if me<>owner or target=me then raise exception 'Only the owner can remove another roommate.'; end if;
 else raise exception 'Unknown membership action.';
 end case;
 if exists(select from public.expense_shares s join public.expenses e on e.id=s.expense_id
 where e.household_id=hid and not s.settled and target in(s.member_id,e.paid_by)) then
 raise exception 'Settle this roommate’s outstanding splits first.'; end if;
 update public.chores set assigned_to=null where household_id=hid and assigned_to=target;
 update public.moving_items set assigned_to=null where household_id=hid and assigned_to=target;
 update public.shopping_items set next_buyer=null where household_id=hid and next_buyer=target;
 delete from public.household_members where household_id=hid and user_id=target;
 update public.households set invite_code=upper(left(replace(gen_random_uuid()::text,'-',''),12)) where id=hid;
end $$;

create or replace function public.delete_my_account() returns void language plpgsql security definer set search_path='' as $$
declare me uuid:=auth.uid();
begin
 perform 1 from auth.users where id=me for update;
 if not found then raise exception 'Sign in first.'; end if;
 if exists(select from public.household_members where user_id=me) or exists(select from public.households where owner_id=me) then
 raise exception 'Leave or close your household before deleting your account.'; end if;
 delete from auth.users where id=me;
end $$;
revoke all on function public.delete_my_account(),public.manage_roommate(uuid,text,uuid),public.record_repayment(uuid),public.join_household(text),public.make_expense_shares(),public.protect_expense_split() from public,anon,authenticated;
grant execute on function public.delete_my_account(),public.manage_roommate(uuid,text,uuid),public.record_repayment(uuid),public.join_household(text) to authenticated;
commit;
