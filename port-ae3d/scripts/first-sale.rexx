/* A first afternoon: cut the home wheat, gather it, sell the sack at the
   trailer, and buy the Bigger Sack if the purse runs to it.
       ./script.sh --show scripts/first-sale.rexx                        */
ADDRESS FARM
"say Off to the home field"
"goto home run"
"face 60 30"
DO pass = 1 TO 10
  "swing 3"
  "gather 5"
  "walk 3"
  LET f = FARM()
  IF f.full THEN LEAVE
END
LET f = FARM()
SAY "Sack:" f.sack "of" f.capacity "worth $" || f.sackValue

"goto trailer run"
"sell"
SAY RESULT "-" DETAIL

LET f = FARM()
IF f.money >= 180 THEN DO
  "goto stall run"
  "buy sack2"
  SAY "Bigger Sack:" RESULT
END
ELSE SAY "Only $" || f.money "- the Bigger Sack is $180"

"goto stall run"
"buy tractor"
IF RESULT = "no funds" THEN SAY "No tractor yet:" DETAIL
EXIT 0
