
function DebugLive {
    declare parameter string to "".
    declare parameter pos to 0.
    set pos to choose 0 if pos < 0 else pos.
    set pos to choose 3 if pos > 1 else pos.
    print string + "       " at(0, 32 + pos).
}


local printOnly to false. //1. print or hud
local printAlso to true. //2. hud also prints

function Verbose {
    declare parameter string to "".
    HUDTEXT(string, 15, 4, 15, white, false).
}

function Alert {
    declare parameter string to "".
    if printOnly {
        print string.
    } else {
        HUDTEXT(string, 15, 4, 15, red, false).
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
        HUDTEXT(string, 15, 4, 15, green, false).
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

function TimeWarpSeconds {
    declare parameter _seconds.

    if _seconds < 3 {
        return.
    }
    kuniverse:timewarp:warpto(time:seconds + (_seconds)).
    wait 2.
    until kuniverse:timewarp:warp = 0 {
        wait 0.
    }
}