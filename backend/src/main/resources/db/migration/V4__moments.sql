-- One row per member. A cleared status keeps its version so stale writes are still detected.
create table current_status (
    couple_id  uuid   not null,
    user_id    uuid   not null,
    kind       text check (kind in ('AWAKE', 'SLEEPING', 'MISSING_YOU', 'FREE_FOR_CALL', 'BUSY')),
    created_at timestamptz,
    expires_at timestamptz,
    version    bigint not null,
    primary key (couple_id, user_id),
    foreign key (couple_id, user_id) references members (couple_id, user_id) on delete cascade,
    check ((kind is null) = (created_at is null) and (kind is null) = (expires_at is null)),
    check (expires_at > created_at)
);

create table interactions (
    id         uuid primary key,
    couple_id  uuid        not null,
    actor_id   uuid        not null,
    kind       text        not null check (kind in ('MISS_YOU_TOO', 'HUG', 'KISS', 'FREE_NOW', 'BUSY_NOW')),
    created_at timestamptz not null,
    expires_at timestamptz not null check (expires_at > created_at),
    foreign key (couple_id, actor_id) references members (couple_id, user_id) on delete cascade
);
create index interactions_latest on interactions (couple_id, actor_id, created_at desc);

-- Short-lived history for support and ordering. Purged within 24 hours.
create table events (
    id         uuid primary key,
    couple_id  uuid        not null,
    actor_id   uuid        not null,
    kind       text        not null,
    revision   bigint      not null,
    created_at timestamptz not null,
    foreign key (couple_id, actor_id) references members (couple_id, user_id) on delete cascade
);
create index events_created on events (created_at);
