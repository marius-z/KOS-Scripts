runPath("0:/boot/_boot_kos.ks", false).
run once "system.ks".

local kosScripts is lexicon(
	"0:/k2.ks", "K2 - launch to orbit(cooked)",
	"0:/reusable_booster.ks", "reusable_booster - boostback",
	"0:/x2.ks", "X2 - boostback launch2",
	"0:/x3.ks", "X3 - launch to orbit(uncooked)",
	"0:/test.ks", "test",
	"0:/execute-next-node.ks", "execute next maneuver node").

/// <summary> Print a prompt listing scripts. </summary>
function KosPrompt {
	PRINT "Select script to execute:". WoodWait(0.1).
	PRINT "0 : Exit kOS". WoodWait(0.1).
	local i is 1.
	FOR kosScript IN kosScripts:keys {
		PRINT i + " : " + kosScripts[kosScript]. WoodWait(0.1).
		SET i TO i + 1.
	}
}

// Main loop - reentered after a script is finished.
KosPrompt().
local userExit to false.
until userExit {
	if terminal:input:haschar {
		local c to terminal:input:getchar().
		local parsed to c:tonumber(-1).
		if 0 < parsed and parsed < kosScripts:length + 1 {
			clearScreen.
			runpath(kosScripts:keys[parsed - 1]).
			AwaitAnyKey().
		} else if  c = "q" {
			runpath("0:/test.ks").
		} else if c = "0" {
			set userExit to true.
		}

		if not userExit {
			PRINT " ".
			wait 1.
			KosPrompt().
		}
		until not terminal:input:haschar {
			terminal:input:getchar().
			wait 0.
		}
	}
}
PRINT "You can switch off the computer now.".
