-- The plans go by the names that people see, also inside. Nobody has bought one yet, except from the test shop.
update purchases set offer = replace(replace(replace(offer, 'smitten_', 'plus_'), 'devoted_', 'pro_'), 'evermore_lifetime', 'lifetime');
