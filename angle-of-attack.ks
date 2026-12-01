run once "DebugList.ks".

// Alternative version using ship's coordinate system directly
FUNCTION AOA_DEBUG_PRINT {
  LOCAL shipForward IS SHIP:FACING:FOREVECTOR.
  LOCAL shipUp IS SHIP:FACING:UPVECTOR.
  LOCAL shipRight IS SHIP:FACING:RIGHTVECTOR.
  LOCAL surfacePrograde IS SHIP:SRFPROGRADE:FOREVECTOR.
  
  // Project surface prograde onto each ship axis
  LOCAL forwardComponent IS VDOT(surfacePrograde, shipForward).
  LOCAL upComponent IS VDOT(surfacePrograde, shipUp).
  LOCAL rightComponent IS VDOT(surfacePrograde, shipRight).
  
  // Calculate angles from components
  LOCAL pitchAOA IS ARCTAN2(upComponent, forwardComponent).
  LOCAL yawAOA IS ARCTAN2(rightComponent, forwardComponent).
  
  // Total magnitude
  LOCAL totalAOA IS VANG(shipForward, surfacePrograde).
  
  // RETURN LEXICON(
  //   "total", totalAOA,
  //   "pitch", pitchAOA,
  //   "yaw", yawAOA,
  //   "forwardComp", forwardComponent,
  //   "upComp", upComponent,
  //   "rightComp", rightComponent
  // ).
  DebugList:debugKeyValue("AOA Total", round(totalAOA, 2)).
  DebugList:debugKeyValue("AOA Pitch", round(pitchAOA, 2)).
  DebugList:debugKeyValue("AOA Yaw", round(yawAOA, 2)).
  DebugList:debugKeyValue("AOA Forward Component", round(forwardComponent, 2)).
  DebugList:debugKeyValue("AOA Up Component", round(upComponent, 2)).
  DebugList:debugKeyValue("AOA Right Component", round(rightComponent, 2)).
}