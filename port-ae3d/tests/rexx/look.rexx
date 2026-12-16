/* What is seen, by band: at the trailer it is near and ahead; from the
   barley sign it is far; and a walk into the house ends at the bed. */
ADDRESS FARM
"goto trailer run"
IF RESULT <> "arrived" THEN EXIT 10
"face trailer"
CALL find NEAR(), "trailer"
IF RESULT = 0 THEN EXIT 11
LET t = ARRAY_GET(NEAR(), RESULT)
IF t.side <> "ahead" THEN EXIT 12
IF t.band <> "near" THEN EXIT 13
CALL find FAR(), "trailer"
IF RESULT <> 0 THEN EXIT 14
"turn 180"
CALL find NEAR(), "trailer"
LET t = ARRAY_GET(NEAR(), RESULT)
IF t.side <> "behind" THEN EXIT 15
"goto barley-sign run"
IF RESULT <> "arrived" THEN EXIT 16
CALL find NEAR(), "trailer"
IF RESULT <> 0 THEN EXIT 17
CALL find MID(), "trailer"
IF RESULT = 0 THEN EXIT 18
CALL find NEAR(), "barley-sign"
IF RESULT = 0 THEN EXIT 19
"goto bed run"
IF RESULT <> "arrived" THEN EXIT 20
CALL find NEAR(), "bed"
IF RESULT = 0 THEN EXIT 21
"goto jetty run"
IF RESULT <> "arrived" THEN EXIT 22
"goto yard run"
IF RESULT <> "arrived" THEN EXIT 23
SAY "look: ok"
EXIT 0

/* The place of the thing called `what` in `things`, 0 when it is not there. */
find:
ARG things, what
DO i = 1 TO ARRAY_LENGTH(things)
  LET one = ARRAY_GET(things, i)
  IF one.name = what THEN RETURN i
END
RETURN 0
