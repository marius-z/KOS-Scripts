runPath("0:/bootKos.ks", false).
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
PRINT "You can switch off the computer now.".

function KosPrompt {
    PRINT "Select script to execute:". WoodWait(0.1).
    PRINT "0 : Exit kOS". WoodWait(0.1).
    PRINT "1 : Start Gravitytransfer East.". WoodWait(0.1).
    PRINT "2 : Start Gravitytransfer NorthEast.". WoodWait(0.1).
    PRINT "3 : Start Gravitytransfer SouthEast.". WoodWait(0.1).
    PRINT "4 : X.".
}