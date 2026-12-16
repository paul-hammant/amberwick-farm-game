/* The core loop by command: cut, gather, sell, and the sale pays what
   the sack was worth. */
ADDRESS FARM
"swing 1"
IF RESULT <> "cut nothing" THEN EXIT 10
"goto home run"
IF RESULT <> "arrived" THEN EXIT 11
LET f = FARM()
IF f.field <> "home" THEN EXIT 12
"face 60 30"
"swing 3"
IF RESULT <> "cut" THEN EXIT 13
LET fell = COUNT
IF fell < 1 THEN EXIT 14
"gather 6"
IF RESULT <> "gathered" THEN EXIT 15
LET f = FARM()
IF f.sack < 1 THEN EXIT 16
IF f.sack <> COUNT THEN EXIT 17
IF f.cut <> fell THEN EXIT 18
LET worth = f.sackValue
"goto trailer run"
IF RESULT <> "arrived" THEN EXIT 19
"sell"
IF RESULT <> "sold" THEN EXIT 20
/* paid what the sack was worth (a first sale's goal may pay more on top) */
IF COUNT <> worth THEN EXIT 21
LET f = FARM()
IF f.sack <> 0 THEN EXIT 22
IF f.money < worth THEN EXIT 23
IF f.earned < worth THEN EXIT 24
SAY "harvest: ok"
EXIT 0
