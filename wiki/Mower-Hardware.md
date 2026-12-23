# Mower hardware

How the mower's electronics split into boards, and how they are wired. **Status: the motor side is wired and tested at full power on the mower, without load (2026-12-16). The bridge link is tested with the autopilot firmware (2026-12-23), and that firmware is still a draft.** The board split was decided on 2026-10-22. The gateway became a modem bridge on 2026-12-06 ([blade-of-grass#96](https://github.com/rmx-lt/blade-of-grass/issues/96)).

## Two boards

| Board | Owns | Firmware repo |
|---|---|---|
| LilyGo T-SIM7600 (ESP32 + SIM7600G-H) | The modem bridge: it copies the modem's bytes to and from the P4 unchanged, and sets the modem pins (PWRKEY, FLIGHT, DTR, STATUS) and its LED for the P4. No MQTT, no TLS, no keys | [rmx-mower-gateway](https://github.com/rmx-lt/rmx-mower-gateway) ([Mower-Gateway](Mower-Gateway)) |
| Guition JC-ESP32P4-M3-DEV (ESP32-P4 + C6) | Positioning (RTK GNSS), motors, blade, battery, **safety**, and all communications: esp_modem with PPP and CMUX through the bridge, MQTT over TLS, the NTRIP client, firmware updates, the device key and certificate, later a phone link through the C6 | [rmx-mower-autopilot](https://github.com/rmx-lt/rmx-mower-autopilot) ([Mower-Autopilot](Mower-Autopilot)) |

The design is as close as possible to one ESP board with the modem on its own UART. If the mower later moves to one board, only the transport of the modem bytes and the driver of the modem pins on the P4 change.

Safety lives on the P4: it stops by itself when the server's command acks or the link to the server are lost (see [Home](Home), architecture).

## The bridge link

One UART with TX and RX only: 921600 baud, 8N1, no RTS/CTS, no reset line. Two channels share it: the modem's bytes, and control messages (pin commands, the modem status, flow control, a start notice, the version of the gateway firmware). The frames and messages are in [Mower-Protocol §14](Mower-Protocol#14-bridge-link-uart).

| T-SIM7600 | Signal | P4 board (JP1) |
|---|---|---|
| GPIO23 | UART2 TX → RX | GPIO33 |
| GPIO19 | UART2 RX ← TX | GPIO32 |
| GND | | GND |

Verified on 2026-12-15 with a test program on the P4: 921600 baud works in both directions without a lost byte ([results](Mower-Gateway-Tools#results-2026-12-15)). Verified on 2026-12-22 and 2026-12-23 with the autopilot firmware: it reads the version of the gateway firmware, and 99200 bytes go to the modem and come back without a wrong byte. This firmware is not merged yet: the draft [rmx-mower-autopilot PR 105](https://github.com/rmx-lt/rmx-mower-autopilot/pull/105). Each board is flashed over its own USB port; the P4 updates its own firmware over LTE.

## Motor and sensor wiring

The P4 reaches everything on the motor side through one I2C bus, one cut-off line (OE) and one analog input. All grounds are common.

| From | To | Level |
|---|---|---|
| P4 GPIO1 (JP1 pin 7) | I2C hub SDA | 3.3 V |
| P4 GPIO2 (JP1 pin 9) | I2C hub SCL | 3.3 V |
| P4 GPIO3 (JP1 pin 11) | PWM board OE, with 2.2 kΩ from OE to the 3.3 V rail | 3.3 V logic |
| P4 GPIO20 (JP1 pin 17) | Battery voltage sensor S | battery voltage / 4.97 |
| P4 GND (JP1) | Common GND | 0 V |
| 5 V rail | P4 JP1 pin 2 or 4 | 5 V (only 4.5 V measured on 2026-12-15: [rmx-mower-autopilot#36](https://github.com/rmx-lt/rmx-mower-autopilot/issues/36)) |
| 3.3 V rail, from its own converter and not from the P4 | VCC of the I2C hub, the PWM board, the three encoders and the three motor drivers | 3.3 V (measured 3.33 V on 2026-12-15) |
| 12 V battery | Motor supply of the three motor drivers | 12 V |

The battery is a TAB Mower U1-32 (lead-acid, 32 Ah). The voltage sensor is a resistor divider: 2.53 V at 12.68 V, measured on 2026-12-15. The setting `battery_scale` is 4.97 since 2026-12-20: with 5.01 the mower read 12.62 V while a multimeter at the battery showed 12.52 V, with the motors off. The sensor's `+` pin is not connected on this module. With the wheels running, the reading is about 0.3 V lower than at the battery, probably because the wheel current shifts the ground (not proven). At 14.8 V it gives about 2.95 V. The current sensor is not connected ([rmx-mower-autopilot#41](https://github.com/rmx-lt/rmx-mower-autopilot/issues/41)).

**On the bench, never connect USB and the 5 V rail to the P4 at the same time.** Nothing separates the two supplies on the board, so they drive the same net ([hub, 5 V power path](https://github.com/jRmx0/esp-knowledge/blob/main/boards/jc-esp32p4-m3-dev.md#5-v-power-path)). Remove the wire to JP1 pin 2 or 4 before you connect USB.

### What a low battery does

Without the 12 V supply, the battery reading is about 4 V. The P4 still runs, but the GNSS module restarts and the I2C bus fails. When the 12 V supply was connected again, both faults stopped. Measured on 2026-12-23 without motors ([all values](https://github.com/rmx-lt/rmx-mower-autopilot/issues/130)):

| Battery reading | Starts | Restarts of the GNSS module | Failures of the I2C bus |
|---|---|---|---|
| 3.8 to 4.0 V | 6 normal starts of 92 s | 2 to 4 in each start | 7 in all |
| 12.06 to 12.22 V | 28 starts of 100 s | 0 | 0 |

- **Rule:** no test of the mower counts when the battery reading is below 11 V. The scripts of the board tests read it before and after each test.
- **Not known:** if the supply of the GNSS module falls, and what happens between 4 V and 10.9 V. Nobody measured the voltage at the module.
- **With running motors:** no restart and no I2C failure in all driving tests of 2026-12-23, with the modem online ([step B11](https://github.com/rmx-lt/rmx-mower-autopilot/issues/139)). The lowest battery reading was 10.90 V, with the wheels and the blade at full power.
- **One restart at 12 V:** the GNSS module restarted once on 2026-12-23, with the motors off. The cause is not known ([rmx-mower-autopilot#130](https://github.com/rmx-lt/rmx-mower-autopilot/issues/130)).
- **Not measured:** if the battery reading is right. It shows about 12.0 V at rest, and the owner says that the battery has more charge than that. A multimeter at the battery must decide it.

### I2C hub channels

The hub is a TCA9548A at [address 0x70](https://github.com/jRmx0/esp-knowledge/blob/main/modules/tca9548a.md#address-and-reset).

| Hub channel | Part | Address |
|---|---|---|
| 1 | PWM board, PCA9685 | 0x40 |
| 5 | Blade encoder, AS5600 | [0x36](https://github.com/jRmx0/esp-knowledge/blob/main/modules/as5600.md#address) |
| 6 | Left wheel encoder, AS5600 | 0x36 |
| 7 | Right wheel encoder, AS5600 | 0x36 |

### Known fault: the modem radio disturbs the I2C bus

Without the 12 V supply, the chips on the I2C bus can stop answering when the modem joins the mobile network or leaves it. At 12 V, this did not happen in 28 starts, and the mower went online in 25 of them ([values](#what-a-low-battery-does)). Measured on 2026-12-23 with the motors off, at a battery reading of 3.88 to 4.01 V ([table](https://github.com/rmx-lt/rmx-mower-autopilot/issues/75#issuecomment-7973926404)):

| Action | Radio of the modem | Starts or switches with a failure |
|---|---|---|
| Modem on | off | 0 of 5 |
| Modem on | on | 5 of 5 |
| Modem off | off | 0 of 5 |
| Modem off | on | 1 of 5 |
| Only the radio off or on | changes | 5 of 10 |

- The bus is gone for 2 to 234 ms. The firmware opens it again by itself. A failure while a motor runs stops the motors, for safety.
- The radio triggers the failure, not the power key or the start current of the modem. In all tests of this table, the 12 V supply was not connected. It is not known yet if the way is the radio signal on the I2C wires or the current peaks of the transmitter.
- **Place of the LTE antenna:** it stays where it is. The developer cannot move it, and at 12 V the fault did not come back, also with running motors ([rmx-mower-autopilot#139](https://github.com/rmx-lt/rmx-mower-autopilot/issues/139)).
- **RST pin of the hub board:** the chip needs a [resistor to 3.3 V](https://github.com/jRmx0/esp-knowledge/blob/main/modules/tca9548a.md#address-and-reset) on this pin, and some boards have it. Not measured yet on the board of the mower.
- The draft [rmx-mower-autopilot PR 107](https://github.com/rmx-lt/rmx-mower-autopilot/pull/107) restarts the modem only while the motors stand. This makes the fault rarer during a drive, but it does not remove it: the modem can also join the network again by itself.

### PWM channels

Each motor has one IBT-2 driver with two PWM inputs, one for each direction. Use only one of the two at a time.

| PWM channel | Motor | Direction | Encoder count |
|---|---|---|---|
| 0 | Right wheel | forward | 7 counts down |
| 1 | Left wheel | forward | 6 counts up |
| 2 | Right wheel | backward | 7 counts up |
| 3 | Left wheel | backward | 6 counts down |
| 4 | Blade | clockwise, seen from above | 5 counts down |
| 5 | Blade | counterclockwise, seen from above | 5 counts up |

The blade cuts in both directions. R_EN and L_EN of every driver are hard-wired on, so the firmware cannot switch a driver off. When OE is high, both PWM inputs are low and the motor [brakes](https://github.com/jRmx0/esp-knowledge/blob/main/modules/ibt-2.md#enable-pins-and-stop-modes), it does not coast.

### Verified on the mower

Checked on 2026-12-16 with bench programs, at up to 25 % duty, with the wheels off the ground and the blade removed:

- **I2C scan:** the hub, the PWM board and the three encoders answer on the channels above. The PWM board also answers at 0x70.
- **Motors:** each motor turns in both directions, on the channels above.
- **OE:** the left wheel, running at 15 % duty, stopped while the P4 was held in reset.
- **Encoders:** no read errors in steps from 10 to 25 % duty, in both directions. With the shaft still, the angle stays within 0.1° (wheels) and about 1° (blade). The angle error within a turn is at most about 1.5°, measured at 20 and 25 % duty.

The wheel encoders report a weak magnet and the blade encoder reports none, but all three measure correctly, also at full speed: no read errors at up to 140 turns per second. Decision (2026-12-16): the magnets stay as they are. So the firmware must not treat the magnet flags of any encoder as a failure. The battery reading of the P4 is not compared with a multimeter yet.

### Drive train

| Part | Value |
|---|---|
| Wheel motors | Two [Bosch 0 390 241 509](https://github.com/jRmx0/esp-knowledge/blob/main/modules/bosch-0390241509.md#gear-ratio), 12 V front wiper motors. The encoders are on the motor shafts, before the gear |
| Wheel diameter | 0.30 m |
| Distance between the tire centers | 0.375 m (see Geometry) |
| Blade motor | 24 V type on 12 V, no gear: one encoder turn is one blade turn |

### Geometry

The owner drew these values in a sketch on 2026-12-21 ([blade-of-grass#140](https://github.com/rmx-lt/blade-of-grass/issues/140)). Nobody checked the sketch with a measurement on the mower, except where the table says it. The firmware holds them as constants and reports them with the command `geometry` ([Mower-Protocol §8](Mower-Protocol#8-autopilot-commands)). The origin is the middle of the drive axle. x points forward and y points left. Values are in millimetres.

| Part | Value | Source |
|---|---|---|
| Body | 275 wide, 580 long, from x = −150 to x = 430 | Sketch |
| Front section | 400 wide (y = ±200), from x = 267.5 to 367.5, joined to the body with 45° chamfers | Sketch |
| Wheel diameter | 300 | Sketch. The [drive train](#drive-train) table has the same value since 2026-12-16 |
| Wheel width | 50 | Sketch |
| Track width | 375, so the wheel centres are at y = ±187.5 | Sketch. A measurement by hand on 2026-12-16 gave 370 |
| Blade | Diameter 220, centre at x = 180, y = 0 | Sketch |
| Cutting width | 220 | The diameter of the only blade |
| GNSS antenna | Above the blade centre: x = 180, y = 0 | Sketch |
| Height of the GNSS antenna above the ground | Not known | Not in the sketch and not measured |

Without the height of the antenna, the firmware cannot calculate the height of the ground. So `position.alt` is the height of the antenna above the sea.

### What the mower can do without load

Measured on 2026-12-16 with the autopilot firmware, with the mower lifted. So these values are without load, and the speeds come from the encoders. How to repeat the tests: [Mower-Autopilot](Mower-Autopilot#run-a-test).

| At 100 % duty | Encoder turns per second | Wheel RPM | Speed |
|---|---|---|---|
| Left wheel forward | 98 | 89 | 1.40 m/s |
| Right wheel forward | 140 | 127 | 2.00 m/s |
| Left wheel backward | 120 | 109 | 1.72 m/s |
| Right wheel backward | 107 | 98 | 1.53 m/s |

- **Top speed straight ahead:** 1.40 m/s, because the left wheel limits it. Each wheel motor is faster in one direction, so equal duty does not drive straight. With the speed control, both wheels hold the target within 2 %.
- **Blade:** 3290 RPM alone, and 3070 RPM while both wheels run at 100 %. Both directions are equal. It needs 1.7 s to 90 % of its speed, and 2.2 s to stop.
- **Start and stop of the wheels:** with a ramp of 150 % duty per second, 0.7 to 1.1 s to 90 % of the speed, and about 0.8 s to stop.
- **Battery:** 12.7 V at rest, 11.75 V with both wheels at 100 %, and 12.5 V with the blade alone. The lowest value of all tests was 11.34 V.
- **Long run:** both wheels ran for 60 s at 100 % without a fault. Motors, drivers and wires did not get too hot.

Use these values as rough estimates.

### Why this wiring

- **3.3 V logic supply:** the P4 drives 3.3 V signals, which are not a safe high for parts that run from 5 V. Levels: [PWM board](https://github.com/jRmx0/esp-knowledge/blob/main/modules/pca9685.md#supply-and-input-levels), [I2C hub](https://github.com/jRmx0/esp-knowledge/blob/main/modules/tca9548a.md#vcc-sets-the-levels), [motor driver](https://github.com/jRmx0/esp-knowledge/blob/main/modules/ibt-2.md#inputs-go-through-a-74hc244).
- **OE line with a pull-up:** the PWM board [keeps its last output](https://github.com/jRmx0/esp-knowledge/blob/main/modules/pca9685.md#outputs-at-power-on-and-when-the-master-stops) when the P4 stops, so the motors would keep running. The pull-up switches the outputs off whenever the P4 does not hold OE low.
- **ALLCALL off:** after power-on, the PWM board also answers at [0x70](https://github.com/jRmx0/esp-knowledge/blob/main/modules/pca9685.md#allcall-address-0x70), the address of the hub. The firmware must switch this off each time the PWM board powers on.

## GNSS module

The module is a WTRTK-980 with a UM980 receiver ([hub, pins](https://github.com/jRmx0/esp-knowledge/blob/main/modules/wtrtk-980.md#pins)). Positions and RTK corrections share one UART, the COM2 of the module: 115200 baud, 8N1.

| WTRTK-980 | Signal | P4 board (JP1) |
|---|---|---|
| TX2 | UART RX of the P4 | GPIO4, pin 13 |
| RX2 | UART TX of the P4 | GPIO5, pin 15 |
| GND | Common GND | |
| VCC | Plus rail of the breadboard, measured in the [allowed range](https://github.com/jRmx0/esp-knowledge/blob/main/modules/wtrtk-980.md#supply-and-levels) of 3.4 to 5 V. Never the 3.3 V rail | |

EN, PPS and COM1 are not connected. Pins 13 and 15 are the 7th and the 8th pin of the column at the board edge, counted from the red antenna. The place of the antenna is in the section Geometry.

- **Why these pins:** after a reset, GPIO4 is an input, so it does not work against the output of the module. GPIO46 and GPIO47 are also free, but their supply pin is separate and can need a regulator that the firmware switches on.
- **Verified on 2026-12-22:** the P4 asked the module for its version and got a complete answer, so both wires work. The module sends no positions by itself on COM2: the firmware must switch them on with one of the [position commands](https://github.com/jRmx0/esp-knowledge/blob/main/modules/wtrtk-980.md#commands-for-the-position). With the antenna at its place on that day, the module gave a position without corrections from 14 to 16 satellites. How to repeat the check: [Mower-Autopilot](Mower-Autopilot#check-the-gnss-module). A position with corrections is not tested yet: [rmx-mower-autopilot#83](https://github.com/rmx-lt/rmx-mower-autopilot/issues/83).

## Why a modem bridge

The first design (2026-10-22) kept LTE and MQTT on the T-SIM7600 and relayed messages to the P4. It was dropped on 2026-12-06: two firmwares that both talk MQTT, a relay protocol with its own acks and queues, and an identity on the modem board cost more than they gave.

- One firmware owns the network, the identity and the updates. The modem board holds no secrets.
- The modem board's firmware is small: no lwIP, TLS, MQTT or OTA.
- A network stack belongs on the board that owns the product logic; a modem board stays a byte pipe.

## Why not the other options

- **SDIO / ESP-Hosted:** the classic ESP32's SDIO slave pins are fixed (2, 4, 12, 13, 14, 15); on the T-SIM7600 GPIO4 is PWRKEY and GPIO12 the LED. The P4's SDIO is already used by its C6.
- **RMII Ethernet:** the ESP32's RMII needs GPIO25–27, which drive the modem.
- **SPI / CAN:** possible, but more work for no gain. The real bottleneck is the modem's own UART (115200 baud, no flow control, about 11 KB/s).
- **ROM flashing of the P4 from the modem board:** the P4 board's CH340C owns UART0, BOOT and CHIP_PU.

## Useful components

- `espressif/esp-serial-flasher`: flashes an ESP32-P4 over UART from another MCU (needs UART0 + BOOT + EN).

## More

Board pinouts are in the public ESP knowledge hub: [T-SIM7600](https://github.com/jRmx0/esp-knowledge/blob/main/boards/t-sim7600.md#lilygo-t-sim7600-esp32--sim7600g-h) and [JC-ESP32P4-M3-DEV](https://github.com/jRmx0/esp-knowledge/blob/main/boards/jc-esp32p4-m3-dev.md#guition-jc-esp32p4-m3-dev-esp32-p4--esp32-c6). Board facts that are true in any project go there; mower-specific decisions go here.
