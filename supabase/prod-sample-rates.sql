-- SAMPLE rates for today (before GST), for testing only. Paste into the Supabase SQL editor and Run.
-- Safe to run again: it replaces today's rate for each item. Real rates are set in the app (Rates).
-- These are rough wholesale figures, not a live market quote: the unit is the product's own unit
-- (kg, litre, dozen; rice is per bag).
insert into public.daily_rates (product_id, rate_date, rate)
select p.id, public.india_today(), r.rate
from public.products p
join (values
  ('Toor dal', 150.00), ('Moong dal', 130.00), ('Mustard', 95.00), ('Cumin', 420.00),
  ('Pepper', 720.00), ('Fenugreek', 110.00), ('Bengal gram dal', 95.00), ('Dry red chilli', 260.00),
  ('Chilli powder', 300.00), ('Coriander powder', 200.00), ('Sambar powder', 320.00),
  ('Turmeric powder', 190.00), ('Chicken podi', 520.00), ('Mutton masala', 540.00),
  ('Sago', 75.00), ('Vermicelli', 70.00), ('Cashew', 780.00), ('Raisins', 360.00),
  ('Cardamom', 2400.00), ('Rava', 58.00), ('Gold Winner oil', 135.00), ('Dalda', 125.00),
  ('Ghee', 620.00), ('Sappatu rice', 1350.00), ('Pongal rice', 1280.00), ('Biryani rice', 120.00),
  ('Sesame oil', 420.00), ('Sugar', 46.00), ('Tamarind', 210.00), ('Appalam', 260.00),
  ('Green peas', 110.00), ('Asafoetida powder', 1800.00), ('Pori kadalai', 95.00),
  ('Tea cup', 180.00), ('Urad dal', 140.00), ('Pattani paruppu', 95.00), ('Rice flour', 58.00),
  ('Maida', 44.00), ('Tutti frutti', 220.00), ('Mochai', 150.00), ('Gram flour', 95.00),
  ('Green gram', 120.00), ('Jaggery', 62.00), ('Wheat flour', 44.00), ('Salt', 22.00)
) as r (name_en, rate) on r.name_en = p.name_en
on conflict (product_id, rate_date) do update set rate = excluded.rate;

select count(*) as rates_today from public.daily_rates where rate_date = public.india_today();
