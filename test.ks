run once "engines.ks".
run once "system.ks".
run once "wait.ks".

local i to 0.
FOR eng IN ship:ENGINES {
    print i + ": S" + eng:stage + "-" + eng:name + " " + round(eng:possiblethrust) + " (" + round(eng:visp) + ")".
    for res in eng:consumedresources:values {
        print " "  + res:name + " " + round(res:maxfuelflow) + "/s (" + round(res:density, 3) + ")".

    }
    set i to i+1.
}.
TimeWarpSeconds(30).

AwaitAnyKey().