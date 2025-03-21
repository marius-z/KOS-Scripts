run once "system.ks".

// Raw Control Gravity Assisted Launch Script for Kerbal Space Program
// Uses ship:control for direct manipulation without steering locks

// ===== CONFIGURABLE PARAMETERS =====
// Set these values before launch
LOCAL target_apoapsis TO 80000.     // Target apoapsis in meters
LOCAL initial_pitch TO 90.          // Initial pitch at launch (vertical = 90)
LOCAL turn_start_altitude TO 1000.   // Altitude to begin gravity turn (meters)
LOCAL turn_end_altitude TO 45000.    // Altitude to end gravity turn (meters)
LOCAL target_heading TO 90.          // Launch heading (90 = east)
LOCAL throttle_reduction_alt TO 35000. // Altitude to start throttle reduction
LOCAL throttle_min TO 0.4.           // Minimum throttle during apoapsis approach

// ===== INITIALIZATION =====
SAS OFF.
RCS OFF.
GEAR OFF.

// Create information display
PRINT "=== RAW CONTROL LAUNCH SEQUENCE ===".
PRINT "Target Apoapsis: " + target_apoapsis + " m".
PRINT "Launch Heading: " + target_heading + " degrees".
PRINT " ".
PRINT "Status: Initialized" AT (0,6).
PRINT "Current Apoapsis: N/A" AT (0,7).
PRINT "Current Altitude: N/A" AT (0,8).
PRINT "Current Pitch: N/A" AT (0,9).
PRINT "Current Heading: N/A" AT (0,10).
PRINT "Time to Apoapsis: N/A" AT (0,11).
PRINT "Throttle: N/A" AT (0,12).
PRINT "Control Input: N/A" AT (0,13).

// ===== PID CONTROLLER SETUP =====
// For smooth attitude control
LOCAL pid_gain_p TO 0.01.            // PID controller proportional gain
LOCAL pid_gain_i TO 0.001.           // PID controller integral gain
LOCAL pid_gain_d TO 0.005.           // PID controller derivative gain
LOCAL pitch_pid TO PIDLOOP(pid_gain_p, pid_gain_i, pid_gain_d).
LOCAL heading_pid TO PIDLOOP(pid_gain_p, pid_gain_i, pid_gain_d).
SET pitch_pid:SETPOINT TO initial_pitch.
SET heading_pid:SETPOINT TO target_heading.

// ===== HELPER FUNCTIONS =====
// Get current pitch angle (0 = horizontal, 90 = vertical up)
FUNCTION get_current_pitch {
    LOCAL up_vector TO SHIP:UP:VECTOR.
    LOCAL facing_vector TO SHIP:FACING:FOREVECTOR.
    LOCAL angle TO VANG(facing_vector, up_vector).
    RETURN 90 - angle.
}

// Get current heading (0 = north, 90 = east)
FUNCTION get_current_heading {
    LOCAL vNorth TO SHIP:NORTH:VECTOR.
    LOCAL vEast TO VCRS(SHIP:UP:VECTOR, vNorth).
    LOCAL facing_horizontal TO VXCL(SHIP:UP:VECTOR, SHIP:FACING:FOREVECTOR).
    
    IF facing_horizontal:MAG < 0.001 {
        RETURN 0. // Default to north if pointing straight up/down
    }
    
    LOCAL north_component TO VDOT(facing_horizontal, vNorth).
    LOCAL east_component TO VDOT(facing_horizontal, vEast).
    
    LOCAL iHeading TO ARCTAN2(east_component, north_component).
    IF iHeading < 0 { SET iHeading TO iHeading + 360. }
    
    RETURN iHeading.
}

// Function to reset control inputs
FUNCTION reset_controls {
    SET SHIP:CONTROL:NEUTRALIZE TO TRUE.
    SET SHIP:CONTROL:PITCH TO 0.
    SET SHIP:CONTROL:YAW TO 0.
    SET SHIP:CONTROL:ROLL TO 0.
}

// ===== MAIN LAUNCH SEQUENCE =====
LOCAL target_pitch TO initial_pitch.
LOCAL done TO FALSE.
LOCAL launch_time TO TIME:SECONDS.
LOCAL last_time TO TIME:SECONDS.
LOCAL integral_error_pitch TO 0.
LOCAL last_error_pitch TO 0.
LOCAL integral_error_heading TO 0.
LOCAL last_error_heading TO 0.

// Countdown
FROM {local countdown to 3.} UNTIL countdown = 0 STEP {SET countdown to countdown - 1.} DO {
    PRINT "Launch in " + countdown + "..." AT (0,15).
    WAIT 1.
}
PRINT "IGNITION!                  " AT (0,15).

// Initial launch setup
SET SHIP:CONTROL:MAINTHROTTLE TO 1.
STAGE.
WAIT UNTIL SHIP:MAXTHRUST > 0.

// Main control loop
UNTIL done {
    LOCAL delta_time TO TIME:SECONDS - last_time.
    SET last_time TO TIME:SECONDS.
    
    // Calculate current attitude
    LOCAL current_pitch TO get_current_pitch().
    LOCAL current_heading TO get_current_heading().
    
    // Calculate desired pitch based on altitude
    IF SHIP:ALTITUDE > turn_start_altitude AND SHIP:ALTITUDE < turn_end_altitude {
        // Proportional mapping of altitude to pitch
        LOCAL altitude_factor TO (SHIP:ALTITUDE - turn_start_altitude) / (turn_end_altitude - turn_start_altitude).
        SET target_pitch TO initial_pitch - (altitude_factor * (initial_pitch - 0)).
    } ELSE IF SHIP:ALTITUDE >= turn_end_altitude {
        SET target_pitch TO 0. // Horizontal at the end of turn
    }
    // Update PID setpoints
    SET pitch_pid:SETPOINT TO target_pitch.
    SET heading_pid:SETPOINT TO target_heading.
    
    // Calculate PID control outputs
    LOCAL pitch_correction TO pitch_pid:UPDATE(TIME:SECONDS, current_pitch).
    LOCAL heading_correction TO heading_pid:UPDATE(TIME:SECONDS, current_heading).
    
    // Apply control corrections (clamped between -1 and 1)
    LOCAL pitch_input TO Clamp1Minus1(pitch_correction).
    LOCAL yaw_input TO Clamp1Minus1(heading_correction).
    
    // Apply control inputs
    SET SHIP:CONTROL:PITCH TO -pitch_input.
    SET SHIP:CONTROL:YAW TO -yaw_input.
    // // Optional: add some roll control to maintain stability
    // SET SHIP:CONTROL:ROLL TO -0.1 * SHIP:ANGULARVEL:Z.
    
    // Throttle management when approaching target apoapsis
    IF SHIP:ORBIT:APOAPSIS > target_apoapsis * 0.9 {
        // Gradually reduce throttle as we approach target
        LOCAL apoapsis_factor TO MIN(1, (target_apoapsis - SHIP:ORBIT:APOAPSIS) / (target_apoapsis * 0.1)).
        SET SHIP:CONTROL:MAINTHROTTLE TO MAX(throttle_min, apoapsis_factor).
    } ELSE IF SHIP:ALTITUDE > throttle_reduction_alt {
        // Gradual reduction of throttle at higher altitudes
        LOCAL altitude_factor TO 1 - ((SHIP:ALTITUDE - throttle_reduction_alt) / 
                                    (turn_end_altitude - throttle_reduction_alt)) * 0.3.
        SET SHIP:CONTROL:MAINTHROTTLE TO altitude_factor.
    }
    
    // Check for staging (when thrust drops significantly)
    IF SHIP:MAXTHRUST < 10 AND STAGE:READY {
        PRINT "Staging..." AT (0,15).
        reset_controls(). // Reset controls before staging
        STAGE.
        WAIT 0.5.
    }
    
    // Update telemetry display
    PRINT "Status: Running      " AT (0,6).
    PRINT "Current Apoapsis: " + ROUND(SHIP:ORBIT:APOAPSIS,0) + " m     " AT (0,7).
    PRINT "Current Altitude: " + ROUND(SHIP:ALTITUDE,0) + " m     " AT (0,8).
    PRINT "Current Pitch: " + ROUND(current_pitch,1) + "° (Target: " + ROUND(target_pitch,1) + "°)     " AT (0,9).
    PRINT "Current Heading: " + ROUND(current_heading,1) + "° (Target: " + ROUND(target_heading,1) + "°)     " AT (0,10).
    PRINT "Time to Apoapsis: " + ROUND(ETA:APOAPSIS,0) + " s     " AT (0,11).
    PRINT "Throttle: " + ROUND(SHIP:CONTROL:MAINTHROTTLE*100,0) + "%     " AT (0,12).
    PRINT "Control: P:" + ROUND(pitch_input,2) + " Y:" + ROUND(yaw_input,2) + "     " AT (0,13).
    
    // Check if target apoapsis reached or exceeded
    IF SHIP:ORBIT:APOAPSIS >= target_apoapsis {
        SET SHIP:CONTROL:MAINTHROTTLE TO 0.
        reset_controls().
        SET done TO TRUE.
        PRINT "Target apoapsis reached!" AT (0,15).
    }
    
    // Safety check - if we've been launching for too long
    IF TIME:SECONDS - launch_time > 600 {
        PRINT "Launch timeout - check rocket design" AT (0,15).
        SET done TO TRUE.
    }
    
    WAIT 0.05. // Higher frequency control loop for better stability
}

// Final status and cleanup
PRINT "=== LAUNCH SEQUENCE COMPLETE ===" AT (0,17).
PRINT "Final Apoapsis: " + ROUND(SHIP:ORBIT:APOAPSIS,0) + " m" AT (0,18).
PRINT "Time to Apoapsis: " + ROUND(ETA:APOAPSIS,0) + " s" AT (0,19).
PRINT "Launch duration: " + ROUND(TIME:SECONDS - launch_time,0) + " s" AT (0,20).

// Final cleanup
reset_controls().

run "circularize-at-current.ks".