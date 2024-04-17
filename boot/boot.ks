@lazyglobal off.
wait until ship:unpacked.
set ship:control:pilotmainthrottle to 0.
clearscreen.
CORE:PART:GETMODULE("kOSProcessor"):DOEVENT("Open Terminal").
set Terminal:CHARHEIGHT to 14.

local woodPc to false.
local woodFactor to choose 1 if woodPc else 0.001.
function WoodWait { parameter _value. if woodPc { wait _value. } }

PRINT "booting...". WoodWait(2).
PRINT "".
PRINT "ICU Staedler 5C@350MHz found.". WoodWait(0.6).
PRINT "10000 KBit RAM found.". WoodWait(0.4).
PRINT "".
PRINT "Loading Kerbal OS.". WoodWait(0.4).
PRINT "Loading drivers...". WoodWait(0.2).
if addons:hasaddon("astrogator") { PRINT "Loading Astrogator modules... ". WoodWait(0.2). }
else { PRINT "Astrogator modules not available!". WoodWait(0). }
PRINT "Loading UI...". WoodWait(0.6).
PRINT "initializing...". WoodWait(0.7).
PRINT "".
PRINT "Kerbal OS loaded. Have a nice day.". WoodWait(0.2).
PRINT "".
KosPrompt().

local userExit to false.
until userExit {

    if terminal:input:haschar {
        local c to terminal:input:getchar().
        if  c = "1" {
            runpath("0:/k2.ks", 180, 90).
        } else if  c = "2" {
            runpath("0:/k2.ks", 180, 45).
        } else if  c = "3" {
            runpath("0:/k2.ks", 180, 135).
        } else if  c = "4" {
            runpath("0:/x1.ks").
        } else if  c = "5" {
            runpath("0:/test.ks").
        } else if c = "0" {
            set userExit to true.
        }

        if not userExit {
            PRINT "".
            wait 1.
            KosPrompt().
        }
        until not terminal:input:haschar {
            terminal:input:getchar().
        }
    }
}
PRINT "You can switch off the computer now".

function KosPrompt {
    PRINT "Select script to execute:". WoodWait(0.1).
    PRINT "0 : Exit kOS". WoodWait(0.1).
    PRINT "1 : Start Gravitytransfer East.". WoodWait(0.1).
    PRINT "2 : Start Gravitytransfer NorthEast.". WoodWait(0.1).
    PRINT "3 : Start Gravitytransfer SouthEast.". WoodWait(0.1).
    PRINT "4 : X.".
}