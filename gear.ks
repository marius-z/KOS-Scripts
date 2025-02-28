

function SetGear {
	parameter _enableGear.
 
	FOR partGear in ship:parts {
		if partGear:HASMODULE("ModuleWheelDeployment") {
			LOCAL moduleGear is partGear:getmodule("ModuleWheelDeployment").
			LOCAL state to moduleGear:getfield("state").
			if (state = "Extended" and not _enableGear) or (state = "Retracted" and _enableGear) {
				moduleGear:doaction("extend/retract", true).
			}
		}
	}
}