{
  # Generic settings for Anycubic Vyper on RPi, mostly lifted from
  # - https://github.com/cryd-s/Vyper_extended/blob/main/printer.cfg
  # - https://github.com/Klipper3d/klipper/blob/master/config/printer-anycubic-vyper-2021.cfg
  #
  # These should generally not need to be tweaked.
  services.klipper.settings = {
    mcu = {
      serial = "/dev/serial/by-id/usb-1a86_USB_Serial-if00-port0";
      restart_method = "command";
    };

    printer = {
      kinematics = "cartesian";
      max_velocity = 300;
      max_accel = 3000;
      max_accel_to_decel = 3000;
      max_z_velocity = 5;
      max_z_accel = 100;
    };

    stepper_x = {
      step_pin = "PC2";
      dir_pin = "PB9";
      enable_pin = "!PC3";
      microsteps = 16;
      rotation_distance = 40;
      endstop_pin = "!PA7";
      position_min = -3;
      position_endstop = -3;
      position_max = 245;
      homing_speed = 30;
    };

    stepper_y = {
      step_pin = "PB8";
      dir_pin = "PB7";
      enable_pin = "!PC13";
      microsteps = 16;
      rotation_distance = 32;
      endstop_pin = "!PC5";
      position_min = -17;
      position_endstop = -17;
      position_max = 245;
      homing_speed = 30;
    };

    stepper_z = {
      step_pin = "PB6";
      dir_pin = "!PB5";
      enable_pin = "!PC14";
      microsteps = 16;
      rotation_distance = 8;
      endstop_pin = "PB2";
      position_endstop = 0;
      position_max = 260;
      position_min = -5;
      homing_speed = 5;
    };

    stepper_z1 = {
      step_pin = "PC0";
      dir_pin = "!PC1";
      enable_pin = "!PC15";
      microsteps = 16;
      rotation_distance = 8;
      endstop_pin = "PC6";
    };

    safe_z_home = {
      home_xy_position = "-3, -17";
      z_hop = "10";
    };

    extruder = {
      step_pin = "PB4";
      dir_pin = "!PB3";
      enable_pin = "!PA15";
      microsteps = 16;
      rotation_distance = 7.6555;
      nozzle_diameter = 0.4;
      filament_diameter = 1.75;
      heater_pin = "PA1";
      sensor_type = "ATC Semitec 104GT-2";
      sensor_pin = "PC4";
      min_temp = 0;
      max_temp = 260;
    };

    "heater_fan extruder_fan".pin = "PB1";

    bed_mesh = {
      mesh_min = "15, 15";
      mesh_max = "230, 230";
      probe_count = "6, 6";
      speed = 40;
    };

    heater_bed = {
      heater_pin = "PA4";
      sensor_type = "EPCOS 100K B57560G104F";
      sensor_pin = "PB0";
      min_temp = "0";
      max_temp = "110";
    };

    fan.pin = "PA0";

    probe = {
      pin = "!PB12";
      activate_gcode = ["PROBE_RESET"];
    };

    "output_pin LED".pin = "PA13";
    "output_pin PROBE_RESET".pin = "PB13";
    "output_pin BEEP" = {
      pin = "PB15";
      pwm = true;
      value = 0;
      shutdown_value = 0;
      cycle_time = 0.001;
    };

    "filament_switch_sensor runout" = {
      switch_pin = "PA5";
      pause_on_runout = true;
    };

    "temperature_sensor Host" = {
      sensor_type = "temperature_host";
      min_temp = 0;
      max_temp = 100;
    };

    "temperature_fan Mainboard" = {
      pin = "PA14";
      sensor_type = "temperature_mcu";
      max_power = 1;
      shutdown_speed = 1;
      hardware_pwm = false;
      kick_start_time = 0.5;
      off_below = 0.4;
      max_temp = 100;
      min_temp = 20;
      target_temp = 50;
      max_speed = 1;
      min_speed = 0.3;
      control = "pid";
      pid_Kp = 1;
      pid_Ki = 1;
      pid_Kd = 1;
    };

    pause_resume = {};
    display_status = {};

    # Some macros. G-Code reference: https://www.klipper3d.org/G-Codes.html
    # helper macro to reset the probe pin
    "gcode_macro PROBE_RESET".gcode = [
      "SET_PIN PIN=probe_reset_pin VALUE=0"
      "G4 P300" # sleep 300ms
      "SET_PIN PIN=probe_reset_pin VALUE=1"
      "G4 P100" # sleep 100ms
    ];

    # beep. boop.
    "gcode_macro M300".gcode = [
      "{% set S = params.S|default(1000)|int %}" # frequency, Hz
      "{% set P = params.P|default(100)|int %}" # duration, ms
      "SET_PIN PIN=beeper_pin VALUE=0.85 CYCLE_TIME={ 1.0/S if S > 0 else 1 }" # beep
      "G4 P{P}" # sleep for duration
      "SET_PIN PIN=beeper_pin VALUE=0"
    ];

    "gcode_macro START_PRINT".gcode = [
      "{% set BED_TEMP = params.T_BED|default(60)|float %}"
      "{% set EXTRUDER_TEMP = params.T_EXTRUDER|default(200)|float %}"

      # start heating bed + nozzle
      "M140 S{BED_TEMP}"
      "M104 S{EXTRUDER_TEMP}"

      "G90" # switch to absolute coordinates
      "G28" # go to origin

      # wait for heating to be done
      "M190 S{BED_TEMP}"
      "M109 S{EXTRUDER_TEMP}"

      "G1 X10 Y5 Z0.2 F1500" # move to starting prime location
      "G92 E0" # reset extruder
      "G1 X80 E10 F600" # move to end prime location while extruding
      "G1 X10 F5000" # do a quick wipe
    ];

    "gcode_macro END_PRINT".gcode = [
      "M140 S0" # disable bed heater
      "M104 S0" # disable nozzle heater
      "M106 S0" # disable fan

      "G91" # switch to relative coordinates
      "G1 X-2 Y-2 E-3 F300" # move away a bit and retract
      "G1 Z10 F3000" # move up

      "G90" # switch to absolute coordinates
      "G1 X0 Y200 F2200" # move the bed to the front
      "M18" # turn motors off
    ];
  };
}
