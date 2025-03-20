
/// <summary> Creates a new file or opens and clears an existing file for writing. </summary>
FUNCTION File_OpenOrCreate {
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

// check if a file with name exists on the specified volume
function file_exists {
  parameter name.
  parameter vol.

  return volume(vol):exists(name).
}

// get a file from KSC
function file_download {
  parameter name.

  if file_exists(name, 1) {
    deletepath(name).
  }

  copypath("0:/" + name, "").
}

// send a file to KSC
function file_upload {
  parameter name.

  if file_exists(name, 0) {
    deletepath("0:/" + name).
  }

  copypath("1:/" + name, "0:/" + name).
}

// delete a file from KSC
function file_delete_ksc {
	parameter name.

	if file_exists(name, 0) {
		deletepath("0:/" + name).
	}
}

// delete a file from the local volume
function file_delete_local {
	parameter name.

  if file_exists(name, 1) {
    deletepath(name).
  }
}