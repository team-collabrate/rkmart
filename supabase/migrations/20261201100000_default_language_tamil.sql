-- Tamil is the default language for new logins. Existing logins that were only ever given the old
-- default ("en") are moved to Tamil too; anyone can switch back with the language button.
alter table public.profiles alter column language set default 'ta';
update public.profiles set language = 'ta' where language = 'en';
