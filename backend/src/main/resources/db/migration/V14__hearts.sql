-- Hearts that people earn by coming by and for achievements. One row per person, which is locked while it changes, so two
-- phones can't earn the same thing twice. Only adds tables: the version before this one keeps running on the same database.
create table wallets (
    user_id       uuid primary key references users (id) on delete cascade,
    balance       int         not null default 0 check (balance >= 0),
    -- Days in a row. Nobody else ever sees them.
    streak        int         not null default 0 check (streak >= 0),
    best          int         not null default 0 check (best >= streak),
    -- The last day that counted, on the calendar of this zone, and the moment it did.
    zone          text        not null default 'UTC',
    last_day      date,
    last_at       timestamptz,
    -- How many count towards an achievement. They stop at its goal: nobody needs to know more.
    moments       int         not null default 0,
    nights        int         not null default 0,
    hugs          int         not null default 0,
    -- What has counted on this day already, so that a kind counts once a day. Emptied a day later.
    counted_day   date,
    counted_kinds text[]      not null default '{}',
    check ((last_day is null) = (last_at is null))
);

-- Every plus and minus. The balance is their sum.
create table heart_entries (
    id         bigint generated always as identity primary key,
    user_id    uuid        not null references users (id) on delete cascade,
    amount     int         not null check (amount <> 0),
    reason     text        not null check (reason in ('VISIT', 'WEEK', 'ACHIEVEMENT')),
    -- The day for VISIT and WEEK, the name of the achievement otherwise. The same thing is never booked twice.
    about      text        not null,
    created_at timestamptz not null,
    unique (user_id, reason, about)
);
create index heart_entries_latest on heart_entries (user_id, id desc);

-- A booked entry never changes. Something wrong is put right with another one.
create function heart_entries_stay() returns trigger language plpgsql as $$
begin
    raise exception 'heart_entries are only ever added to';
end $$;
create trigger heart_entries_stay before update on heart_entries for each statement execute function heart_entries_stay();
