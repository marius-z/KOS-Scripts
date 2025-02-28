@lazyglobal off.
parameter _isWoodPc to false.
wait until ship:unpacked.
set ship:control:pilotmainthrottle to 0.
clearscreen.
CORE:PART:GETMODULE("kOSProcessor"):DOEVENT("Open Terminal").
set Terminal:CHARHEIGHT to 14.

function WoodWait { parameter _value. if _isWoodPc { wait _value. } }

PRINT "booting...". WoodWait(2).
PRINT "".
PRINT "ICU Staedler 5C@350MHz found.". WoodWait(0.6).
PRINT "10000 KBit RAM found.". WoodWait(0.4).
PRINT "".
PRINT "Loading Kerbal OS.". WoodWait(0.4).
PRINT "Loading drivers...". WoodWait(0.2).
if addons:hasaddon("astrogator") { PRINT "Loading Astrogator modules... ". WoodWait(0.2). }
else { PRINT "Astrogator modules not available!". WoodWait(0). }
if ADDONS:TR:AVAILABLE { PRINT "Loading Trajectories " + ADDONS:TR:GetVersion() + "". WoodWait(0.2). }
else { PRINT "Trajectories is not available.". WoodWait(0). }
PRINT "Loading UI...". WoodWait(0.6).
PRINT "initializing...". WoodWait(0.7).
PRINT "".
PRINT "Kerbal OS loaded. Have a nice day.". WoodWait(0.2).