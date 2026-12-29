create table invites (
    id          uuid primary key,
    owner_id    uuid        not null references users (id) on delete cascade,
    claimant_id uuid references users (id) on delete cascade,
    code_digest bytea       not null unique,
    created_at  timestamptz not null,
    expires_at  timestamptz not null,
    closed_at   timestamptz,
    check (claimant_id <> owner_id)
);
create unique index invites_one_open_per_owner on invites (owner_id) where closed_at is null;
create index invites_claimant on invites (claimant_id) where closed_at is null;

create table confirmations (
    invite_id    uuid        not null references invites (id) on delete cascade,
    user_id      uuid        not null references users (id) on delete cascade,
    confirmed_at timestamptz not null,
    primary key (invite_id, user_id)
);
