-- Alerts: the Tamil text now uses simple written Tamil instead of spoken forms. Same logic, same
-- permissions (create or replace keeps who may run each function); only the Tamil words change.

create or replace function public.notify_new_order() returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_shop text;
  v_admin uuid;
begin
  select name_en into v_shop from public.shops where id = new.shop_id;
  -- The admin who entered the order does not need an alert about it.
  for v_admin in
    select id from public.profiles
    where role = 'admin' and is_active and id is distinct from new.placed_by
  loop
    perform public.notify(
      v_admin, 'order.new',
      'New order', coalesce(v_shop, 'A shop') || ' placed an order.',
      'புது ஆர்டர்', coalesce(v_shop, 'ஒரு கடை') || ' ஆர்டர் போட்டுள்ளது.',
      '/admin/orders/' || new.id
    );
  end loop;
  return new;
end;
$$;

create or replace function public.notify_delivered() returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_no text;
  v_owes numeric;
  v_user uuid;
begin
  if not (old.status is distinct from 'delivered' and new.status = 'delivered') then return new; end if;
  select invoice_no into v_no from public.invoices where order_id = new.id and status = 'issued';
  v_owes := public.shop_owes(new.shop_id);
  for v_user in select id from public.profiles where shop_id = new.shop_id and role = 'shop' and is_active loop
    perform public.notify(
      v_user, 'delivery.done',
      'Order delivered',
      case when v_owes > 0
        then 'Bill ' || coalesce(v_no, '') || ' delivered. Payment due: ' || public.money_text(v_owes) || '.'
        else 'Bill ' || coalesce(v_no, '') || ' delivered. Nothing is due. Thank you!' end,
      'ஆர்டர் டெலிவரி ஆனது',
      case when v_owes > 0
        then 'பில் ' || coalesce(v_no, '') || ' டெலிவரி ஆனது. கட்ட வேண்டியது: ' || public.money_text(v_owes) || '.'
        else 'பில் ' || coalesce(v_no, '') || ' டெலிவரி ஆனது. பாக்கி இல்லை. நன்றி!' end,
      '/shop/payments'
    );
  end loop;
  return new;
end;
$$;

create or replace function public.notify_payment() returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_owes numeric := public.shop_owes(new.shop_id);
  v_user uuid;
begin
  for v_user in select id from public.profiles where shop_id = new.shop_id and role = 'shop' and is_active loop
    perform public.notify(
      v_user, 'payment.received',
      'Payment received',
      'RK received ' || public.money_text(new.amount) || '. ' ||
        case when v_owes > 0 then 'Still due: ' || public.money_text(v_owes) || '.' else 'Nothing is due. Thank you!' end,
      'பணம் பெறப்பட்டது',
      'RK-க்கு ' || public.money_text(new.amount) || ' பெறப்பட்டது. ' ||
        case when v_owes > 0 then 'இன்னும் பாக்கி: ' || public.money_text(v_owes) || '.' else 'பாக்கி இல்லை. நன்றி!' end,
      '/shop/payments'
    );
  end loop;
  return new;
end;
$$;

create or replace function public.enqueue_payment_reminders() returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_shop record;
  v_user uuid;
  v_owes numeric;
  v_count integer := 0;
begin
  for v_shop in select id from public.shops where is_active loop
    v_owes := public.shop_owes(v_shop.id);
    continue when v_owes <= 0;
    for v_user in
      select p.id from public.profiles p
      where p.shop_id = v_shop.id and p.role = 'shop' and p.is_active
        and not exists (
          select 1 from public.notifications n
          where n.profile_id = p.id and n.kind = 'payment.reminder'
            and n.created_at > now() - interval '20 hours'
        )
    loop
      perform public.notify(
        v_user, 'payment.reminder',
        'Payment reminder',
        'Please pay ' || public.money_text(v_owes) || ' to RK.',
        'பணம் நினைவூட்டல்',
        'RK-க்கு ' || public.money_text(v_owes) || ' கட்டுங்கள்.',
        '/shop/payments'
      );
      v_count := v_count + 1;
    end loop;
  end loop;
  return v_count;
end;
$$;
