# dim.lua - ArduPilot Servo Dimming Controller

A Lua script for ArduPilot that provides dynamic servo control with dimming effect based on RC channel input.

## Features

- **Three-state servo control** based on RC Channel 7 position
- **Smooth dimming effect** when channel is at middle position (1500 PWM)
- **Fixed output values** for low and high positions
- **Automatic state detection** with configurable tolerance
- **GCS status messages** for state changes

## Behavior

| RC Channel 7 Position | Servo Output 7 Behavior |
|----------------------|-------------------------|
| < 1450 PWM (Low)     | Fixed at 988 PWM |
| 1450-1550 PWM (Mid)  | **Oscillates** smoothly between 1000-2000 PWM |
| > 1550 PWM (High)    | Fixed at 2010 PWM |

## Installation

1. Copy `dim.lua` to your flight controller's SD card in the `scripts` folder
2. Ensure scripting is enabled in ArduPilot parameters:
   - Set `SCR_ENABLE = 1`
   - Set `SCR_HEAP_SIZE` to at least `32768` (32KB recommended)
3. Configure Servo 7 parameters as needed (function, min, max, trim)
4. Reboot the flight controller

## Configuration

All configurable parameters are at the top of the script:

```lua
local RC_CH = 7              -- RC input channel to monitor
local SERVO_CH = 6           -- Servo output (0-based: 6 = Output 7)
local THRESHOLD_PWM = 1500   -- Middle position threshold
local TOLERANCE = 50         -- +/- range for dimming activation
local LOW_OUTPUT = 988       -- Fixed PWM when channel is low
local HIGH_OUTPUT = 2010     -- Fixed PWM when channel is high
local MIN_PWM = 1000         -- Minimum PWM during dimming
local MAX_PWM = 2000         -- Maximum PWM during dimming
local DIM_SPEED = 5          -- PWM units per cycle (higher = faster)
local UPDATE_RATE_MS = 10    -- Update interval in milliseconds
```

### Adjusting Dimming Speed

To make dimming **faster**: Increase `DIM_SPEED` (e.g., 10, 15, 20)
To make dimming **slower**: Decrease `DIM_SPEED` (e.g., 2, 3)
To make dimming **smoother**: Decrease `UPDATE_RATE_MS` (e.g., 5, 10)

## Requirements

- ArduPilot firmware with Lua scripting support (Copter 4.0+, Plane 4.0+, Rover 4.0+)
- Flight controller with sufficient memory for scripting
- SD card for script storage
- RC transmitter with at least 7 channels

## Use Cases

- **LED dimming control** - Smooth brightness transitions
- **Servo-based lighting** - Theater-style lighting effects
- **Camera exposure control** - Gradual ND filter adjustments
- **Payload control** - Variable speed actuators
- **Special effects** - Dynamic visual indicators

## Troubleshooting

### Script not loading
- Check GCS messages for "Lua: dim.lua loaded - CH7@1500 dims Servo7"
- Verify `SCR_ENABLE = 1` and flight controller has been rebooted
- Ensure `SCR_HEAP_SIZE` is sufficient (min 32768)

### Wrong servo affected
- Remember: Servo output uses **0-based indexing** in Lua
- `SERVO_CH = 6` controls Servo Output 7
- `SERVO_CH = 7` controls Servo Output 8

### No dimming effect
- Check RC Channel 7 is at ~1500 PWM (use RC calibration screen)
- Adjust `TOLERANCE` if needed (default ±50)
- Verify servo is not disabled in parameters

### Dimming too fast/slow
- Adjust `DIM_SPEED` for oscillation speed
- Adjust `UPDATE_RATE_MS` for update frequency

## Technical Notes

- Uses `SRV_Channels:set_output_pwm_chan_timeout()` for servo control
- Timeout set to prevent servo freeze if script stops
- State tracking prevents message spam in GCS
- RC channel uses 1-based indexing, servo output uses 0-based

## License

This script is provided as-is for use with ArduPilot.

## Version History

- **v1.0** - Initial release with three-state control and dimming effect

## Author

Created for ArduPilot-based balloon/UAV applications.

## Support

For issues or questions:
- Check ArduPilot Lua scripting documentation
- Review GCS messages for error information
- Verify parameter settings match your configuration
