-- One more small gesture. Only widens what may be stored, so the version before this one keeps running on the same database.
alter table interactions
    drop constraint interactions_kind_check,
    add constraint interactions_kind_check check (kind in ('MISS_YOU_TOO', 'HUG', 'KISS', 'HI', 'FREE_NOW', 'BUSY_NOW'));
