-- Hearts can be spent. Unlocking something is an entry like any other, only with a minus, and it is also what says that
-- someone owns it. The unique key from V14 sees to it that nothing is paid twice. Only widens what may be stored.
alter table heart_entries
    drop constraint heart_entries_reason_check,
    add constraint heart_entries_reason_check check (reason in ('VISIT', 'WEEK', 'ACHIEVEMENT', 'UNLOCK')),
    add constraint heart_entries_unlock_check check ((reason = 'UNLOCK') = (amount < 0));
