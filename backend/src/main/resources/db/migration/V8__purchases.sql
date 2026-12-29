-- What a store confirmed about a purchase. No payment details, no receipts.
create table purchases (
    id         uuid primary key,
    user_id    uuid        not null references users (id) on delete cascade,
    store      text        not null check (store in ('SANDBOX', 'GOOGLE', 'APPLE')),
    reference  text        not null,
    offer      text        not null,
    state      text        not null check (state in ('PENDING', 'ACTIVE', 'GRACE', 'CANCELED', 'EXPIRED', 'REFUNDED', 'REVOKED')),
    expires_at timestamptz,
    -- When the store said so. News that arrives late never replaces newer news.
    told_at    timestamptz not null,
    created_at timestamptz not null,
    -- One purchase belongs to one account.
    unique (store, reference)
);
create index purchases_owner on purchases (user_id);
