/* What the shop says: each refusal by its name, and a sale. */
ADDRESS FARM
"buy tractor"
IF RESULT <> "not at the stall" THEN EXIT 10
IF RC = 0 THEN EXIT 11
"sell"
IF RESULT <> "not at the trailer" THEN EXIT 12
"goto trailer run"
IF RESULT <> "arrived" THEN EXIT 13
"sell"
IF RESULT <> "sack empty" THEN EXIT 14
"goto stall run"
IF RESULT <> "arrived" THEN EXIT 15
"buy tractor"
IF RESULT <> "no funds" THEN EXIT 16
"buy nonsense"
IF RESULT <> "unknown item" THEN EXIT 17
"money 3000"
"buy combine"
IF RESULT <> "locked" THEN EXIT 18
"buy tractor"
IF RESULT <> "bought" THEN EXIT 19
IF RC <> 0 THEN EXIT 20
IF COUNT <> 2800 THEN EXIT 21
LET f = FARM()
/* paid for (a goal met by the buying may pay something back) */
IF f.money >= 3000 THEN EXIT 22
"buy tractor"
IF RESULT <> "owned" THEN EXIT 23
"buy barley"
IF RESULT <> "not at the sign" THEN EXIT 24
"money 1200"
"goto barley-sign run"
IF RESULT <> "arrived" THEN EXIT 25
"buy barley"
IF RESULT <> "bought" THEN EXIT 26
LET b = FIELD("barley")
IF b.owned = false THEN EXIT 27
"frobnicate"
IF RESULT <> "unknown command" THEN EXIT 28
"goto nowhere"
IF RESULT <> "unknown place" THEN EXIT 29
SAY "shop: ok"
EXIT 0
