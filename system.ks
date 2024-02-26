
function DebugLive {
    declare parameter string to "".
    declare parameter pos to 0.
    set pos to choose 0 if pos < 0 else pos.
    set pos to choose 3 if pos > 1 else pos.
    print string + "       " at(0, 32 + pos).
}

local printOnly to false. //1. print or hud
local printAlso to true. //2. hud also prints
function Alert {
    declare parameter string to "".
    if printOnly {
        print string.
    } else {
        HUDTEXT(string, 15, 2, 15, red, false).
        if printAlso {
            print string.
        }
    }
}

function Success {
    declare parameter string to "".
    if printOnly {
        print string.
    } else {
        HUDTEXT(string, 15, 2, 15, green, false).
        if printAlso {
            print string.
        }
    }
}


function AwaitAnyKey {
    DiscardInputBuffer().
    print "Press any key to continue...".

    local userExit to false.
    until userExit {
        if terminal:input:haschar {
            terminal:input:getchar().
            set userExit to true.
        }
    }
}

function DiscardInputBuffer {
    until not terminal:input:haschar {
        terminal:input:getchar().
    }
}.

function TimeWarpTo {
    declare parameter timeParam.

    kuniverse:timewarp:warpto(timeParam - 1).
}