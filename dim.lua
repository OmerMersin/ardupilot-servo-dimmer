-- dim.lua (ArduCopter/ArduPilot)
-- Controls Servo Output 7 to dim (oscillate) between 1000-2000 PWM
-- when RC Channel 7 is at 1500 (middle position)

local RC_CH = 7           -- Monitor RC Channel 7
local SERVO_CH = 6        -- Control Servo Output 7 (0-based index: 6 = Output 7)
local THRESHOLD_PWM = 1500  -- Middle position for dimming
local TOLERANCE = 50      -- +/- tolerance for dimming trigger
local LOW_OUTPUT = 988    -- Output PWM when CH7 < 1500
local HIGH_OUTPUT = 2010  -- Output PWM when CH7 > 1500
local MIN_PWM = 1000      -- Minimum servo PWM for dimming
local MAX_PWM = 2000      -- Maximum servo PWM for dimming
local DIM_SPEED = 5       -- PWM change per update cycle
local UPDATE_RATE_MS = 10 -- Update every 20ms

local current_pwm = MIN_PWM
local direction = 1       -- 1 for increasing, -1 for decreasing
local last_state = nil    -- Track last state

local function update_dimming()
  -- Update PWM value
  current_pwm = current_pwm + (direction * DIM_SPEED)
  
  -- Reverse direction at limits
  if current_pwm >= MAX_PWM then
    current_pwm = MAX_PWM
    direction = -1
  elseif current_pwm <= MIN_PWM then
    current_pwm = MIN_PWM
    direction = 1
  end
  
  -- Set servo output
  SRV_Channels:set_output_pwm_chan_timeout(SERVO_CH, current_pwm, 100)
end

function update()
  local pwm = rc:get_pwm(RC_CH)
  
  if pwm == nil or pwm < 900 then
    return update, UPDATE_RATE_MS
  end
  
  local state
  
  -- Check if CH7 is at 1500 (middle position for dimming)
  if math.abs(pwm - THRESHOLD_PWM) <= TOLERANCE then
    state = "DIM"
    update_dimming()
    
    if state ~= last_state then
      gcs:send_text(6, "Lua: Dimming activated on Servo 7")
      last_state = state
    end
  elseif pwm < (THRESHOLD_PWM - TOLERANCE) then
    state = "LOW"
    SRV_Channels:set_output_pwm_chan_timeout(SERVO_CH, LOW_OUTPUT, 200)
    
    if state ~= last_state then
      gcs:send_text(6, string.format("Lua: CH7=%d -> Servo7=%d (LOW)", pwm, LOW_OUTPUT))
      current_pwm = MIN_PWM
      direction = 1
      last_state = state
    end
  else
    state = "HIGH"
    SRV_Channels:set_output_pwm_chan_timeout(SERVO_CH, HIGH_OUTPUT, 200)
    
    if state ~= last_state then
      gcs:send_text(6, string.format("Lua: CH7=%d -> Servo7=%d (HIGH)", pwm, HIGH_OUTPUT))
      current_pwm = MIN_PWM
      direction = 1
      last_state = state
    end
  end
  
  return update, UPDATE_RATE_MS
end

gcs:send_text(6, "Lua: dim.lua loaded - CH7@1500 dims Servo7")
return update, UPDATE_RATE_MS