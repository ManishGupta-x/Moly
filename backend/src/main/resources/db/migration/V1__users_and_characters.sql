create table users (
    id         uuid primary key,
    email      text        not null unique check (email = lower(email)),
    nickname   text check (char_length(nickname) between 1 and 24),
    state      text        not null default 'ACTIVE' check (state in ('ACTIVE', 'DELETING')),
    created_at timestamptz not null
);

create table characters (
    user_id       uuid primary key references users (id) on delete cascade,
    look          jsonb       not null,
    asset_version int         not null check (asset_version > 0),
    revision      int         not null default 1,
    updated_at    timestamptz not null
);

-- Email sign-in codes. Only a keyed digest is stored. One live code per address.
create table login_codes (
    email      text primary key,
    digest     bytea       not null,
    attempts   int         not null default 0,
    expires_at timestamptz not null
);

-- One row per signed-in installation. Tokens are opaque and stored as SHA-256.
create table sessions (
    id         uuid primary key,
    user_id    uuid        not null references users (id) on delete cascade,
    created_at timestamptz not null
);
create index sessions_user on sessions (user_id);

create table tokens (
    hash       bytea primary key,
    session_id uuid        not null references sessions (id) on delete cascade,
    kind       text        not null check (kind in ('ACCESS', 'REFRESH', 'WIDGET')),
    expires_at timestamptz not null,
    used_at    timestamptz
);
create index tokens_session on tokens (session_id, kind);
create index tokens_expiry on tokens (expires_at);

create table rate_limits (
    bucket       text primary key,
    hits         int         not null,
    window_ends  timestamptz not null
);
