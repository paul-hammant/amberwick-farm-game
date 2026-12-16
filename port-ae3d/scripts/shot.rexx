/* For a screenshot of the farmer at work, seen from behind: cut a little
   of the home wheat, gather it, and stand there (shoot-script.sh). */
ADDRESS FARM
"goto home run"
"face 60 30"
"swing 4"
"walk 2"
"swing 2"
"view third"
"say Steered by Rexx: " || COUNT || " plants cut"
"gather 60"
