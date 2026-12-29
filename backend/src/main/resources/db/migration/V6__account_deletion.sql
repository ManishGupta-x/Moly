-- Set when someone asks to delete their account, which hides them at once. Signing in again clears it.
-- After that time housekeeping deletes the row, and everything personal goes with it.
alter table users
    drop column state,
    add column erase_after timestamptz;
