-- Playing a game, and moments that people name themselves. Only widens what may be stored, so the version before this one
-- keeps running on the same database: it leaves title and sign alone, and they are only read for an 'OWN' one.
alter table current_status
    add column title text check (char_length(title) between 1 and 20),
    add column sign text check (char_length(sign) between 1 and 32),
    add constraint current_status_own_check check (kind <> 'OWN' or (title is not null and sign is not null)),
    drop constraint current_status_kind_check,
    add constraint current_status_kind_check check (kind in ('AWAKE', 'SLEEPING', 'MISSING_YOU', 'FREE_FOR_CALL', 'BUSY',
        'IN_MEETING', 'STUDYING', 'FOCUSING', 'ON_MY_WAY', 'TAKING_BREAK', 'NEED_HUG',
        'THINKING_OF_YOU', 'LOVE_YOU', 'EATING', 'WORKING_OUT', 'WATCHING', 'UNWELL', 'TRAVELLING', 'GAMING', 'OWN'));
