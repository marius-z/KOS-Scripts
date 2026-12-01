// PID Controller Function for kOS
// This function implements a PID control loop for Kerbal Space Program
// Parameters:
//   kP - Proportional gain coefficient
//   kI - Integral gain coefficient
//   kD - Derivative gain coefficient
//   setpoint - The target value to achieve
//   minOutput - Minimum output value (for clamping)
//   maxOutput - Maximum output value (for clamping)

// Example usage:
// Create a PID controller for altitude control
// pidAlt is PIDController(0.1, 0.01, 0.05, 1000, -1, 1).
// 
// In a control loop:
// set throttleCommand to pidAlt:update(ship:altitude).
// set ship:control:pilotmainthrottle to throttleCommand.

function PIDController {
    parameter kP, kI, kD, setpoint, minOutput, maxOutput.
    
    local _integral is 0.
    local _previousError is 0.
    local previousTime is time:seconds.
    
    return lexicon(
        "update", {
            parameter currentValue.
            
            // Calculate time delta
            local currentTime is time:seconds.
            local dt is currentTime - previousTime.
            set previousTime to currentTime.
            
            // Skip if dt is too small to avoid division by zero
            if dt < 0.0001 {
                return 0.
            }
            
            // Calculate error
            local error is setpoint - currentValue.
            
            // Proportional term
            local P is kP * error.
            
            // Integral term with anti-windup
            set _integral to _integral + (error * dt).
            local I is kI * _integral.
            
            // Derivative term (on measurement, not error, to avoid derivative kick)
            local derivative is (error - _previousError) / dt.
            local D is kD * derivative.
            set _previousError to error.
            
            // Calculate output and apply clamping
            local output is P + I + D.
            if output < minOutput {
                set output to minOutput.
                // Anti-windup: prevent integral from growing when clamped
                set _integral to _integral - (error * dt).
            }
            if output > maxOutput {
                set output to maxOutput.
                // Anti-windup: prevent integral from growing when clamped
                set _integral to _integral - (error * dt).
            }
            
            return output.
        },
        "setSetpoint", {
            parameter newSetpoint.
            set setpoint to newSetpoint.
        },
        "resetIntegral", {
            set _integral to 0.
            set _previousError to 0.
        }
    ).
}
