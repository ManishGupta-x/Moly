-- Real purchases, which RevenueCat checks with the App Store and Google Play. Only adds.
alter table purchases
    drop constraint purchases_store_check,
    add constraint purchases_store_check check (store in ('SANDBOX', 'GOOGLE', 'APPLE', 'REVENUECAT'));

-- Accounts that are gone, until RevenueCat has forgotten them too. A random id, and nothing else is left of them.
create table erased_users (
    id        uuid        primary key,
    erased_at timestamptz not null
);
