# Mower hardware

How the mower's electronics split into boards. **Status: design only, not built.** The board split was decided on 2026-10-22. The gateway became a modem bridge on 2026-12-06 ([blade-of-grass#96](https://github.com/rmx-lt/blade-of-grass/issues/96)).

## Two boards

| Board | Owns | Firmware repo |
|---|---|---|
| LilyGo T-SIM7600 (ESP32 + SIM7600G-H) | The modem bridge: it copies the modem's bytes to and from the P4 unchanged, and sets the modem pins (PWRKEY, FLIGHT, DTR, STATUS) and its LED for the P4. No MQTT, no TLS, no keys | [rmx-mower-gateway](https://github.com/rmx-lt/rmx-mower-gateway) ([Mower-Gateway](Mower-Gateway)) |
| Guition JC-ESP32P4-M3-DEV (ESP32-P4 + C6) | Positioning (RTK GNSS), motors, blade, battery, **safety**, and all communications: esp_modem with PPP and CMUX through the bridge, MQTT over TLS, the NTRIP client, firmware updates, the device key and certificate, later a phone link through the C6 | [rmx-mower-autopilot](https://github.com/rmx-lt/rmx-mower-autopilot) ([Mower-Autopilot](Mower-Autopilot)) |

The design is as close as possible to one ESP board with the modem on its own UART. If the mower later moves to one board, only the transport of the modem bytes and the driver of the modem pins on the P4 change.

Safety lives on the P4: it stops by itself when the server's command acks or the link to the server are lost (see [Home](Home), architecture).

## The bridge link

One UART with TX and RX only: 921600 baud, 8N1, no RTS/CTS, no reset line. Two channels share it: the modem's bytes, and control messages (pin commands, the modem status, flow control, a start notice). The frames and messages are in [Mower-Protocol §14](Mower-Protocol#14-bridge-link-uart).

| T-SIM7600 | Signal | P4 board (JP1) |
|---|---|---|
| GPIO23 | UART2 TX → RX | GPIO33 |
| GPIO19 | UART2 RX ← TX | GPIO32 |
| GND | | GND |

Not verified on hardware yet. Each board is flashed over its own USB port; the P4 updates its own firmware over LTE.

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
