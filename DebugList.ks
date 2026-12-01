
function DebugListHandler {
	parameter _xPos to 36.
	parameter _yPos to 0.
	parameter _enabled to true.
	LOCAL _yCount to 12.
	LOCAL _categoryAccess to lexicon().
	LOCAL _categoryPositions to lexicon(). 
	LOCAL _cleanSpaces is "".// Pre-compute spaces string for cleaning
	FROM {local i is 0.} UNTIL i >= TERMINAL:WIDTH - _xPos STEP {set i to i + 1.} DO {
		set _cleanSpaces to _cleanSpaces + " ".
	}

	function GetOrAddCategoryPosition {
		parameter category.
		
		// First check if we already know this category's position
		if _categoryPositions:haskey(category) {
			set _categoryAccess[category] to time:seconds.
			return _categoryPositions[category].
		}
		// If not found, add it
		local pos is _categoryAccess:keys:length.
		_categoryAccess:add(category, time:seconds).
		_categoryPositions:add(category, pos).
		return pos.
	}

	function Clean {
		LOCAL pos to _yCount.
		until pos = 0 {
			print _cleanSpaces at(_xPos, pos).
			set pos to pos - 1.
		}
	}

	function Enable {
		set _enabled to true.
	}
	function Disable {
		set _enabled to false.
	}
	
	return lexicon(
		"enable", {
			Enable().
		},
		"disable", {
			Disable().
		},
		"clean", {
			Clean().
		},
		"clearCategories", {
			_categoryAccess:clear.
			_categoryPositions:clear.
			Clean().
		},
		"debug", {
			parameter category.
			parameter message.
			if not _enabled {
				return.
			}
			local yPos to GetOrAddCategoryPosition(category).
			print message + "       " at(_xPos, _yPos + yPos).
		},
		"debugKeyValue", {
			parameter keyAndCategory.
			parameter value.
			if not _enabled {
				return.
			}
			local yPos to GetOrAddCategoryPosition(keyAndCategory).
			print keyAndCategory + ": " + value + "       " at(_xPos, _yPos + yPos).
		}
	).
}

GLOBAL DebugList is DebugListHandler(36, 0, true).