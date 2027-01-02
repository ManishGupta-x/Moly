-- Hearts for watching an ad, for who wants to. An ad is announced before it is shown, and booked once Google has confirmed
-- with its signature that it was watched. Google gets to know the id of the row and nothing about the person. Only adds.
alter table heart_entries
    drop constraint heart_entries_reason_check,
    add constraint heart_entries_reason_check check (reason in ('VISIT', 'WEEK', 'ACHIEVEMENT', 'UNLOCK', 'AD'));

-- Kept for two days: long enough to know how many there were today, wherever that is.
create table ad_watches (
    id         uuid        primary key,
    user_id    uuid        not null references users (id) on delete cascade,
    created_at timestamptz not null,
    booked_at  timestamptz
);
create index ad_watches_latest on ad_watches (user_id, created_at desc);
