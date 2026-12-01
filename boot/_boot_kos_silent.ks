/// this script is an initial setup for a kOS computer.
/// it will:
/// - wait for the ship to be unpacked
/// - open the terminal 
@lazyglobal off.
wait until ship:unpacked.
set ship:control:pilotmainthrottle to 0.
clearscreen.
CORE:PART:GETMODULE("kOSProcessor"):DOEVENT("Open Terminal").
set Terminal:CHARHEIGHT to 14.