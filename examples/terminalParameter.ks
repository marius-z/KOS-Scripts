// This script allows the user to adjust a parameter using keyboard input.
local terminalParameter to -1.
when terminal:input:haschar then {
  local character to terminal:input:getchar().
    if character = "w" {
      set terminalParameter to terminalParameter + 0.1.
      HUDTEXT("Terminal parameter: " + round(terminalParameter, 1), 2, 4, 15, green, false).
    }
    else if character = "s" {
      set terminalParameter to terminalParameter - 0.1.
      HUDTEXT("Terminal parameter: " + round(terminalParameter, 1), 2, 4, 15, green, false).
    }
    else if character = "d" {
      set terminalParameter to 0.
      HUDTEXT("Terminal parameter: " + round(terminalParameter, 1), 2, 4, 15, green, false).
    }
    preserve.
}