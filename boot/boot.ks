@lazyglobal off.
wait until ship:unpacked.
set ship:control:pilotmainthrottle to 0.
clearscreen.
CORE:PART:GETMODULE("kOSProcessor"):DOEVENT("Open Terminal").
set Terminal:CHARHEIGHT to 14.

local woodPc to false.
local woodFactor to choose 1 if woodPc else 0.01.

PRINT "booting...".wait 2*woodFactor.
PRINT "".
PRINT "ICU Staedler 5C@350MHz found.".wait 0.6*woodFactor.
PRINT "10000 KBit RAM found.".wait 0.4*woodFactor.
PRINT "".
PRINT "Kerbal OS loading.".wait 0.4*woodFactor.
PRINT "Loading drivers...".wait 0.2*woodFactor.
runpath("0:/stage.ks").
PRINT "loading UI...".wait 0.6*woodFactor.
PRINT "initializing...".wait 0.7*woodFactor.
PRINT "".
PRINT "Kerbal OS loaded. Have a nice day.".wait 0.2*woodFactor.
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
        } else if c = "0" {
            set userExit to true.
        }

        if not userExit {
            PRINT "Program resulted in code 0.". wait 1.
            PRINT "".
            KosPrompt().
        }
        until not terminal:input:haschar {
            terminal:input:getchar().
        }
    }
}
PRINT "You can switch off the computer now".

function KosPrompt {
    PRINT "Select script to execute:".wait 0.2 * woodFactor.
    PRINT "0 : Exit kOS".wait 0.2.
    PRINT "1 : Start Gravitytransfer East.".wait 0.2.
    PRINT "2 : Start Gravitytransfer NorthEast.".wait 0.2.
    PRINT "3 : Start Gravitytransfer SouthEast.".wait 0.2.
    PRINT "4 : X.".wait 0.01.
}