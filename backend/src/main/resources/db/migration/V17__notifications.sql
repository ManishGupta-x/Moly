-- Visible notifications on iPhones, for whoever said yes to them. A hint can now carry news that is worth one: which
-- revision it was, and until when it makes sense to hear of it. Not what it was. Only adds columns, so the version before
-- this one keeps running on the same database.
alter table devices
    add column alerts             boolean not null default false,
    add column alert_spent_until  timestamptz;
alter table outbox
    add column alert_revision bigint,
    add column alert_until    timestamptz;
