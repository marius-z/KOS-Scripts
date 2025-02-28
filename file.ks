
/// <summary> 
FUNCTION OpenOrCreateNew {
	PARAMETER filePath.
	PARAMETER addTimeStamp is true.

	if addTimeStamp {
		LOCAL timeString to time:full:replace(":", ""):replace(" ", "").
		LOCAL iDot to filePath:findlast(".").
		if iDot > -1 {
			LOCAL withoutExtension to filePath:substring(0, iDot).
			LOCAL extension to filePath:substring(iDot + 1).
			SET filePath to withoutExtension + timeString + "." + extension.
		} else {
			SET filePath to filePath + timeString.
		}
	}

	IF NOT EXISTS(filePath) {
		return CREATE(filePath).
	}
	ELSE {
		LOCAL fileHandle TO OPEN(filePath).
		fileHandle:CLEAR().
		return fileHandle.
	}
}