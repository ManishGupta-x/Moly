-- For quiet pushes: the address of an iPhone's widget (iOS 26 and later), until when the allowance of each address is used
-- up, and which addresses know the latest news already. Only adds columns, so the version before this one keeps running
-- on the same database.
alter table devices
    add column encrypted_widget_token bytea,
    add column app_spent_until        timestamptz,
    add column widget_spent_until     timestamptz;
alter table outbox add column told text[] not null default '{}';
