runPath("0:/boot/_boot_kos_silent.ks").
run once "FuelJuggler.ks".
clearScreen.

local ship_bounds to ship:bounds.

global v_abs to vecDrawArgs({return ship_bounds:abscenter.}, {return 10*ship:facing:topvector.}, yellow, "center", 1, true).
global v_com to vecDrawArgs(v(0,0,0), {return 10*ship:facing:topvector.}, yellow, "mass", 1, true).

local juggler to FuelJuggler(list("topTank", "centerTank", "centerTank0", "botTank"), ship_bounds).

local i to 0.
when terminal:input:haschar then {
  local character to terminal:input:getchar().
    if character = "w" {
      set i to i + 0.1.
    }
    else if character = "s" {
      set i to i - 0.1.
    }
    else if character = "d" {
      set i to 0.
    }
    preserve.
}

PRINT "FuelJuggler COM offset target:".
PRINT "FuelJuggler test controls. w:forward, s:back, d:center".
until false {
	print "FuelJuggler COM offset target: " + round(i, 4) + "  " at (0,0).
	juggler:BalanceAsync(i).

	wait until true.
}