-- The day the two of them count from, if they want to. Only adds a column, so the version before this one keeps running
-- on the same database.
alter table couples add column together_since date;
