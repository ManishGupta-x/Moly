create table devices (
    id              uuid primary key,
    session_id      uuid        not null unique references sessions (id) on delete cascade,
    platform        text        not null check (platform in ('ANDROID', 'IOS')),
    encrypted_token bytea       not null,
    updated_at      timestamptz not null
);

-- Transactional outbox. At most one pending hint per recipient, so bursts coalesce.
create table outbox (
    id              bigint generated always as identity primary key,
    couple_id       uuid        not null references couples (id) on delete cascade,
    recipient_id    uuid        not null references users (id) on delete cascade,
    revision        bigint      not null,
    attempts        int         not null default 0,
    next_attempt_at timestamptz not null,
    done_at         timestamptz,
    outcome         text
);
create unique index outbox_one_pending on outbox (couple_id, recipient_id) where done_at is null;
create index outbox_due on outbox (next_attempt_at) where done_at is null;

-- Idempotency-Key ledger. Replays return fresh, re-authorised state instead of a stored body.
create table requests (
    user_id    uuid        not null references users (id) on delete cascade,
    request_id text        not null check (char_length(request_id) between 16 and 64),
    digest     bytea       not null,
    created_at timestamptz not null,
    primary key (user_id, request_id)
);
create index requests_created on requests (created_at);

-- Content-free security trail. user_id is kept without a foreign key so it survives erasure as an opaque id.
create table security_audit (
    id         bigint generated always as identity primary key,
    user_id    uuid,
    action     text        not null,
    created_at timestamptz not null
);
create index security_audit_created on security_audit (created_at);
