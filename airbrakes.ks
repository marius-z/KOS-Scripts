global

function airbrakes_enable {
	parameter _enableAllControls to true.
	FOR airbrake IN ship:PARTSNAMED("airbrake1") {
		LOCAL module to airbrake:getmodule("ModuleAeroSurface").
	  module:doaction("extend", true).
		if _enableAllControls {
			module:doaction("activate all controls", true).
		}
	}.
	FOR airbrake IN ship:PARTSNAMED("Grid Fin S Titanium") {
		LOCAL module to airbrake:getmodule("ModuleControlSurface").
	  module:doaction("extend", true).
		if _enableAllControls {
			module:doaction("activate all controls", true).
		}
		set module to airbrake:getmodule("ModuleAnimateGeneric").
	  module:doaction("toggle fins", true).
	}.
	// print "Airbrakes engaged.".
}

function airbrakes_disable {
	FOR airbrake IN ship:PARTSNAMED("airbrake1") {
		LOCAL moduleAeroSurface to airbrake:getmodule("ModuleAeroSurface").
	  moduleAeroSurface:doaction("retract", true).
		moduleAeroSurface:doaction("deactivate all controls", true).
	}.
	// print "Airbrakes disengaged.".
}