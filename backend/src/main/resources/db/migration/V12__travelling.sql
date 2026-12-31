-- One more. Only widens what may be stored, so the version before this one keeps running on the same database.
alter table current_status
    drop constraint current_status_kind_check,
    add constraint current_status_kind_check check (kind in ('AWAKE', 'SLEEPING', 'MISSING_YOU', 'FREE_FOR_CALL', 'BUSY',
        'IN_MEETING', 'STUDYING', 'FOCUSING', 'ON_MY_WAY', 'TAKING_BREAK', 'NEED_HUG',
        'THINKING_OF_YOU', 'LOVE_YOU', 'EATING', 'WORKING_OUT', 'WATCHING', 'UNWELL', 'TRAVELLING'));
