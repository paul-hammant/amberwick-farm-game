/* What the farmer can see from where he stands, in three bands: near
   (within 15 m), mid (to 60 m) and far.
       ./script.sh scripts/look-around.rexx                              */
LET f = FARM()
SAY "Day" f.day f.clock || ", " || f.weather || ", $" || f.money || ", on" f.on "at" f.x f.z
CALL band "near", NEAR()
CALL band "mid", MID()
CALL band "far", FAR()
EXIT 0

band:
ARG title, things
SAY title || ":"
DO i = 1 TO ARRAY_LENGTH(things)
  LET t = ARRAY_GET(things, i)
  SAY "  " || t.name "(" || t.kind || ")" t.metres "m" t.side t.note
END
RETURN
