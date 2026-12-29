create table couples (
    id         uuid primary key,
    revision   bigint      not null default 1,
    created_at timestamptz not null,
    ended_at   timestamptz
);

create table members (
    couple_id uuid    not null references couples (id) on delete cascade,
    user_id   uuid    not null references users (id) on delete cascade,
    slot      char(1) not null check (slot in ('A', 'B')),
    paused    boolean not null default false,
    left_at   timestamptz,
    primary key (couple_id, user_id),
    unique (couple_id, slot)
);
-- The database itself guarantees one active couple per person.
create unique index members_one_active_couple on members (user_id) where left_at is null;
