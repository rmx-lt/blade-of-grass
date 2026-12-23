# Mower-Protocol

The contract between the mower and the server: MQTT topics and payloads, commands, path and border transfer, corrections, the direct link, how a mower gets its certificates, and the bridge link between the mower's two boards. The server ([Server-App](Server-App)), the gateway firmware ([Mower-Gateway](Mower-Gateway)), the autopilot firmware ([Mower-Autopilot](Mower-Autopilot)) and the device simulator are written against this page.

**Contract version: 0.7.**

Changed on 2026-11-15 within version 0.1: what the mower follows is a **path**, not a job (§11). The names are `path_start`, mode `path`, `path.point`, `bad_path`, `path_paused`, `path_resumed` and the topics `autopilot/path/…`; the key `path.points` is new. A path segment has a `type` (`transit`, `edge`, `fill`) in place of `blade`; paths and `follow` carry no `speed`; the command `speed_limit` and the state field of that name are new (§7.1, §8, §11). The server and the device simulator follow all of it. The gateway is not affected.

Changed on 2026-12-06, version 0.2: the gateway board is a modem bridge ([blade-of-grass#96](https://github.com/rmx-lt/blade-of-grass/issues/96)). The autopilot runs all of the communications and holds the mower's one MQTT connection, and the mower is one device under `mower/<name>/…`, with no `mower/<name>/` level in its topics. The `gateway/…` topics are gone. `mower/<name>/status` takes the last will, `ntrip_set` and `ntrip_clear` are autopilot commands (§8), and the signal and data-usage metrics are in the autopilot's catalogue (§7.2, §16). §6 now holds only the firmware update. The board-link relay is replaced by the bridge link (§14). Gone: the gateway's firmware update, `restart`, `ping`, `autopilot_reset`, the heartbeat, `autopilot_link`, `ntrip`, `operator` and the `link.*` metrics.

Changed on 2026-12-16, version 0.3: a phone or a laptop can control the mower over the mower's own Wi-Fi, without the server ([blade-of-grass#114](https://github.com/rmx-lt/blade-of-grass/issues/114)). §17 defines that direct link. New for it: the state field `control` (§7.1) and the error `not_in_control` (§5). The messages between the mower and the server did not change otherwise.

Changed on 2026-12-16, version 0.4: the app at `https://app.rmx.lt` controls the mower over the mower's Wi-Fi ([blade-of-grass#119](https://github.com/rmx-lt/blade-of-grass/issues/119)). The direct link is encrypted, has a public name and accepts only the origin of the app (§17.1, §17.2). The mower serves no page. The command `blade` needs an `rpm` when it starts the blade, and the mower holds that speed (§7.1, §8). New are the command `cert` and the state field `cert_until` (§7.1, §17.6).

Changed on 2026-12-17 within version 0.4: the battery never blocks the mower ([blade-of-grass#123](https://github.com/rmx-lt/blade-of-grass/issues/123)). The fault `battery_low` and the event `battery_low` are gone (§7.1, §7.3). `battery.v` and `battery.pct` stay.

Changed on 2026-12-21, version 0.5 ([blade-of-grass#68](https://github.com/rmx-lt/blade-of-grass/issues/68)). The new command `geometry` returns the mower's shape, wheels, antenna and blades (§8, Geometry). A position of the mower is the middle of its drive axle, not the antenna (§4).

Changed on 2026-12-22 within version 0.5: the autopilot can ask the gateway board which firmware it runs, with VERSION_GET and VERSION on the bridge link ([blade-of-grass#171](https://github.com/rmx-lt/blade-of-grass/issues/171), §14.3, §14.5). The messages between the mower and the server did not change.

Changed on 2026-12-22, version 0.6: a mower gets its certificates from the server with a one-time code ([blade-of-grass#167](https://github.com/rmx-lt/blade-of-grass/issues/167)). §18 is new. The mower now serves one page without encryption, which shows the code (§17.1, §18.5). The first certificate does not come over USB any more (§17.2, §17.6). The MQTT messages did not change.

Changed on 2026-12-22, version 0.7: every command works on every connection ([blade-of-grass#163](https://github.com/rmx-lt/blade-of-grass/issues/163)). §5.1 is new: it lists the exceptions and the rules that differ between the server and the direct link. The direct link takes the message `monitor` (§17.3). §2 says which versions the server accepts. The commands `status`, `tasks`, `memory` and `network` are new ([blade-of-grass#164](https://github.com/rmx-lt/blade-of-grass/issues/164), §8.1). Logs, crash reports, the command `log_level` and the metric `direct.rssi` are new ([blade-of-grass#165](https://github.com/rmx-lt/blade-of-grass/issues/165), §19, §16.5).

Changed on 2026-12-22 within version 0.7: a mower also asks for new certificates when the broker refuses its login certificate ([blade-of-grass#168](https://github.com/rmx-lt/blade-of-grass/issues/168), §18.1, §18.5). The messages did not change.

Changed on 2026-12-23 within version 0.7: §7.2 says how the telemetry shows a GNSS module that does not answer ([blade-of-grass#180](https://github.com/rmx-lt/blade-of-grass/issues/180)). The messages did not change.

Changed on 2026-12-23 within version 0.7: a TCP reset right after the mower accepted the certificate of the broker also counts as a refused login ([blade-of-grass#184](https://github.com/rmx-lt/blade-of-grass/issues/184), §18.1). The messages did not change.

Changed on 2026-12-23 within version 0.7: the mower stops after 0.4 s without a setpoint, not 0.5 s, and it follows a setpoint from the server only when it can know its age ([blade-of-grass#186](https://github.com/rmx-lt/blade-of-grass/issues/186), §5.1, §9, §17.4, §17.5). The messages did not change.

Changed on 2026-12-23 within version 0.7: §16.4 says when `position.heading` is null ([blade-of-grass#190](https://github.com/rmx-lt/blade-of-grass/issues/190)). The messages did not change.

Changed on 2026-12-23 within version 0.7: the mower passes only whole and undamaged RTCM 3 messages to the GNSS module, and §13 has the pauses between two connections to the caster ([blade-of-grass#194](https://github.com/rmx-lt/blade-of-grass/issues/194), §8, §13). The messages did not change.

Changed on 2026-12-23 within version 0.7: events and log lines that wait survive a restart (§4.3, §19.1), the mower keeps 16 KB of log lines and not 64 KB (§19.1), and at most 16 streams run at a time (§15) ([blade-of-grass#196](https://github.com/rmx-lt/blade-of-grass/issues/196)). The messages did not change.

Changed on 2026-12-23 within version 0.7: the mower refuses `ntrip_set` and `ntrip_clear` while a motor runs ([blade-of-grass#198](https://github.com/rmx-lt/blade-of-grass/issues/198), §8, §13). The messages did not change.

Changed on 2026-12-23 within version 0.7: the server sends refused or unanswered NTRIP settings again by itself ([blade-of-grass#200](https://github.com/rmx-lt/blade-of-grass/issues/200), §8, §13). The messages did not change.

Changed on 2026-12-23 within version 0.7: §9 gives the final stop time: 0.4 s in the mower, within 0.5 s over the Wi-Fi and within 1 s over LTE ([blade-of-grass#208](https://github.com/rmx-lt/blade-of-grass/issues/208)). The messages did not change.

Changed on 2026-12-23 within version 0.7: firmware images have no signature any more ([blade-of-grass#210](https://github.com/rmx-lt/blade-of-grass/issues/210), §6, §12). The messages did not change.

**Status:** this page is the target. The server implements version 0.1 on MQTT, with commands and chunk transfer. The full gateway firmware implemented the gateway side of version 0.1 on the gateway board (tag `gateway-full-final` of rmx-mower-gateway). The gateway now runs as a modem bridge and implements §14. The autopilot implements the direct link (§17) with seven commands: `stop`, `manual_start`, `manual_stop`, `blade`, `clear_fault`, `speed_limit` and `cert`. The others follow with [rmx-mower-autopilot#84](https://github.com/rmx-lt/rmx-mower-autopilot/issues/84). Its end of the bridge link works on the real boards but is not merged yet: the draft [rmx-mower-autopilot PR 105](https://github.com/rmx-lt/rmx-mower-autopilot/pull/105). It has no connection to the server yet. The server implements the one-time code (§18), and the autopilot does not yet ([rmx-mower-autopilot#77](https://github.com/rmx-lt/rmx-mower-autopilot/issues/77)). Until then, the autopilot gets the certificate of the direct link over USB. The position that the autopilot sends is the place of its antenna, and not yet the reference point of §4. The change is in the draft [rmx-mower-autopilot PR 129](https://github.com/rmx-lt/rmx-mower-autopilot/pull/129). With it, the position is the reference point as soon as the heading is known, but `position.alt` stays the height of the antenna, because [nobody measured that height above the ground](Mower-Hardware#geometry). Events and streams are in the draft [rmx-mower-autopilot PR 131](https://github.com/rmx-lt/rmx-mower-autopilot/pull/131), logs in [PR 135](https://github.com/rmx-lt/rmx-mower-autopilot/pull/135), and crash reports in [PR 138](https://github.com/rmx-lt/rmx-mower-autopilot/pull/138).

## Contents

1. [Roles](#1-roles)
2. [Version](#2-version)
3. [Topics](#3-topics)
4. [Common rules](#4-common-rules)
5. [Commands and acks](#5-commands-and-acks)
6. [Firmware update](#6-firmware-update)
7. [Autopilot state, telemetry and events](#7-autopilot-state-telemetry-and-events)
8. [Autopilot commands](#8-autopilot-commands)
9. [Live driving](#9-live-driving)
10. [Border recording](#10-border-recording)
11. [Paths](#11-paths)
12. [Chunk transfer](#12-chunk-transfer)
13. [Corrections (NTRIP)](#13-corrections-ntrip)
14. [Bridge link (UART)](#14-bridge-link-uart)
15. [Monitor](#15-monitor)
16. [Metrics](#16-metrics)
17. [Direct link (Wi-Fi)](#17-direct-link-wi-fi)
18. [Certificates by one-time code](#18-certificates-by-one-time-code)
19. [Logs and crash reports](#19-logs-and-crash-reports)

## 1. Roles

| Part | Role |
|---|---|
| **Server** (rmx-server-app) | Owns maps and planning. Plans every path, keeps the draft border during recording, sends commands, stores telemetry, and gives the mowers their certificates (§18). The only publisher of commands on MQTT. |
| **Gateway** (T-SIM7600 board) | The modem bridge: it copies the modem's bytes between the SIM7600G-H modem and the autopilot unchanged, and sets the modem pins and its LED when the autopilot asks (§14). It has no MQTT connection and holds no secrets. |
| **Autopilot** (ESP32-P4 board) | Everything about the mower: positioning (RTK GNSS), drive motors, blade, battery. It also runs all of the communications: LTE through the gateway's modem (§14), the MQTT connection, the NTRIP client and firmware download, and the direct link for a phone through its C6 (§17). On MQTT the mower is one device: the autopilot's topics (§3). It holds no map and goes only where it is told. |

Hardware the contract assumes: drive motors with encoders, blade motor(s) with an encoder, battery voltage and current, an RTK GNSS receiver with one antenna. There is no dock and there are no safety sensors, so the contract has no docking and no safety rules beyond the live-driving timeout (§9). The modem's own GNSS is not used.

## 2. Version

- The version is `major.minor`. Each side reports the version it implements in its retained state message (`protocol`, §7.1). Other messages carry no version.
- A minor version only adds: new topics, new commands, new optional fields. Receivers ignore fields and events they do not know and answer an unknown command with `unknown_cmd`.
- A major version may change or remove anything. While the major version is 0, a minor version may too.
- The server accepts a mower that reports version 0.5 or a later minor version of 0. Versions 0.6 and 0.7 only add to 0.5, so the mower and the server do not have to change on the same day. A later version that changes or removes something raises this lower limit here.
- When a board reports a `protocol` the server does not support, the server shows that and sends that board no command except `ota`.
- Version 1 is the fully operational mower.

## 3. Topics

A device's name is the CN of its client certificate ([Device-CA](Device-CA)): 1–32 characters of `[A-Za-z0-9_-]`. A name that is given with a one-time code is narrower (§18.4). The broker forces the MQTT client id to the name and limits each device to `mower/<name>/#`, plus read access to `mower/status/server`. `status` cannot be a device name, because of that shared topic.

The mower is one device on MQTT, and its topics are `mower/<name>/…`. The gateway board has no MQTT connection.

| Topic | Direction | QoS | Retained | Payload | § |
|---|---|---|---|---|---|
| `mower/status/server` | server → all | 1 | yes | `online` / `offline` (server's last will) | |
| `mower/<name>/status` | up | 1 | yes | `online` / `offline` (the mower's last will) | 7.1 |
| `mower/<name>/state` | up | 1 | yes | JSON | 7.1 |
| `mower/<name>/telemetry` | up | 0 | no | JSON | 7.2 |
| `mower/<name>/event` | up | 1 | no | JSON | 7.3 |
| `mower/<name>/cmd` | down | 1 | no | JSON command | 5, 8 |
| `mower/<name>/cmd/ack` | up | 1 | no | JSON ack | 5 |
| `mower/<name>/drive` | down | 0 | no | JSON setpoint | 9 |
| `mower/<name>/recording` | up | 1 | no | JSON points | 10 |
| `mower/<name>/monitor` | up | 0 | no | JSON samples | 15 |
| `mower/<name>/metrics/<part>` | up | 1 | yes | JSON catalogue | 16 |
| `mower/<name>/path/req`, `…/chunk`, `…/res` | up, down, down | 1 | no | chunk transfer | 11, 12 |
| `mower/<name>/fw/req`, `…/chunk`, `…/res` | up, down, down | 1 | no | chunk transfer | 12 |
| `mower/<name>/log` | up | 1 | no | JSON log lines | 19.1 |
| `mower/<name>/crash/info`, `…/req`, `…/chunk`, `…/res`, `…/done` | up, down, up, up, down | 1 | no | crash report | 19.3 |

"Up" is device → server, "down" is server → device.

**MQTT connection.** The autopilot and the server connect with a clean session, so nothing published while a side was offline is delivered later. The autopilot's keep-alive is 15 s.

## 4. Common rules

- JSON payloads on MQTT are one UTF-8 object, at most **4096 bytes**. Unknown fields are ignored. The limit is for messages, not for files (§11, §12).
- An **id** (command id, session, path, request id) is 1–64 characters of `[A-Za-z0-9_-]`.
- **Position** is latitude and longitude in degrees with 8 decimals, as the RTK receiver reports them (with LitPOS corrections that is the ETRS89 frame, a few decimetres from the WGS84 of satellite imagery). A point is the array `[lat, lon]`. Each side converts to metres internally; no local coordinate system is shared.
- **The mower's position** is its reference point: the middle of the drive axle, on the ground. The mower turns about this point. Every position the mower sends or follows is this point: telemetry, recorded border points and path points. The mower corrects for the place of its antenna itself.
- **Units:** metres, seconds, m/s, rad/s, volts, amperes, watts. Headings are degrees clockwise from true north, 0–360.
- Only the status, state and metric catalogue topics are retained.
- **The mower supplies finished values.** Anything computed from measurements (battery level, power) is computed on the mower and sent; the server stores and shows what it gets and holds no formulas or constants about the mower's hardware. Which values a board measures, their units, ranges and warning levels come from the board's own catalogue (§16), not from this page.

### 4.1 Time and boot

- **Time** is Unix time in seconds; `time` fields may carry a fraction (`1794650000.25`). `expires_at` is a whole number.
- The autopilot sets its clock from network time (SNTP) after it connects and keeps it within 0.1 s. The server uses network time too.
- A message made while the clock is not set yet is still sent, with `time: null`.
- **`boot`** is a board's boot counter: a whole number that grows by one every time the board starts, kept across restarts. It is not a time. It is in state, telemetry and events. A new `boot` value tells the server that the board restarted: its counters (§16.3) start again from 0 and its open commands are gone (§5).

### 4.2 Server link

The autopilot acts on whether the server can be reached. It is defined once, here:

- The **server link is up** when the autopilot's MQTT connection is up **and** the retained `mower/status/server` says `online`. A server that has crashed while the broker still runs therefore counts as down.
- The **server link is lost** when it has been down for 10 s without a break. Shorter drops change nothing.
- When the link comes up (also the first time after a boot), the autopilot publishes its state and its metric catalogue again (§7.1, §16.1).

What the autopilot does when the link is lost is in §7.1 and §15 (monitor streams).

### 4.3 Reliable messages

Commands, acks, state, events, recorded points, catalogues, log lines, crash reports and chunk requests are **reliable**: QoS 1 on MQTT. Telemetry, monitor samples and live-driving setpoints are not: a lost one is simply gone.

Reliable does not mean guaranteed. Events and log lines wait in a memory that keeps its content over a restart and a crash, but not over a loss of power. Another reliable message is still lost when the autopilot restarts with it in hand, or when the mower is offline longer than its MQTT client keeps unsent messages. Each flow says how it recovers: commands by the server's resend (§5), recorded points by visible gaps (§10), chunks by the requester's retry (§12, §19.3), log lines by visible gaps (§19.1), state by publishing again when the link comes up (§4.2).

## 5. Commands and acks

Commands go to `mower/<name>/cmd`. Only the server publishes commands there. A client of the direct link sends the same commands over that link (§17). §5.1 has the exceptions and the differences.

```jsonc
// command
{ "id": "c-8f2a", "cmd": "follow", "expires_at": 1794650060, "points": [[54.68712345, 25.27965432]] }

// ack: accepted (long-running commands only)
{ "id": "c-8f2a", "cmd": "follow", "ok": true, "state": "accepted", "time": 1794650001.10 }
// ack: final, success
{ "id": "c-8f2a", "cmd": "follow", "ok": true, "state": "done", "result": {}, "time": 1794650041.72 }
// ack: final, failure
{ "id": "c-8f2a", "cmd": "follow", "ok": false, "state": "failed", "error": "no_fix", "message": "No fixed RTK solution", "time": 1794650020.03 }
```

| Field | Rule |
|---|---|
| `id` | Required. An id (§4), unique per command. |
| `cmd` | Required. The command name. Its parameters are further fields of the same object. |
| `expires_at` | Optional. The command is refused with `expired` when the time is past, and with `no_clock` when the receiver's clock is not set. |

Acks:

- Every command gets exactly **one final ack**: `state: "done"` or `state: "failed"`. A long-running command (marked in §8) first gets an ack with `state: "accepted"`.
- `result` is an object and may be present on any ack, also on a failure. `message` is text for people; programs read `error` and `result`.
- A long-running command that is ended by `stop` gets the final ack `cancelled`. One that ends because the autopilot enters `fault` gets the fault code as its `error` (§7.1).
- Acks never carry secrets.

Lost acks and repeats:

- A receiver remembers every command id for at least **2 minutes**, with the last ack it sent for it. When the same id arrives again it does not run the command again: it sends that last ack again (`accepted` while the command still runs, the final ack afterwards).
- When the server gets no ack within 5 s, it sends the command again **with the same id**, up to 3 times. After that the outcome is unknown and the server reads it from the board's state.
- When a board's `boot` value changes, the server treats every open command of that board as failed. The exception is `ota`, which restarts the board itself: its final ack after the restart settles the command (§6).
- A command without a usable `id` (not an object, or `id` missing or not valid) gets the ack `bad_request` with an empty `id`.

Error codes shared by both receivers:

| `error` | When |
|---|---|
| `bad_request` | Not a command object, or a parameter is missing or invalid |
| `unknown_cmd` | The command name is not known |
| `expired` | `expires_at` is past |
| `no_clock` | `expires_at` is set and the clock is not |
| `busy` | A firmware update is running (§6, §8) |
| `wrong_mode` | The command is not allowed in the current mode (autopilot) |
| `cancelled` | A long-running command was ended by `stop` |
| `not_in_control` | The other side controls the mower: the server or the direct link (§17.4) |
| `failed` | Anything else; `message` says what |

Commands may define more codes; they are listed with the command.

### 5.1 The same commands on every connection

A person reaches the mower over two connections: through the server (MQTT) and over the direct link (§17). Every command of §8 works on both, with the same parameters, acks, errors and effect. This table lists every exception:

| Command | Works only | Why |
|---|---|---|
| `cert` | over the direct link | It brings the certificate of that link from the app. Through the server, a mower gets its certificates with a one-time code (§18) |
| `ntrip_set`, `ntrip_clear` | through the server | The server keeps the caster settings and sends them again when they change. A change from another side would be unknown to the server |
| `ota` | through the server | The mower downloads the image from the server, and the new version confirms itself by reaching the server (§6) |
| `path_start` | through the server | The mower downloads the path file from the server. The server checks each path against the map first, because the mower has no map (§11) |
| `record_start`, `record_stop` | through the server | The recorded points go to the server, which owns the border and its sessions (§10) |

On the other connection, these commands fail with `unknown_cmd`.

The rest of the rules differ only where the connection itself is different:

| Rule | Through the server | Over the direct link |
|---|---|---|
| Clock: `expires_at` in a command | Allowed. Without a set clock the command fails with `no_clock` | The same rule. The client does not send it, because a mower without internet has no clock |
| Command ids | Unique among the commands of the server | Unique among the commands of the link. The mower remembers the ids of each connection separately, and sends an ack only to the connection that the command came from |
| No ack | The server sends the command again with the same id after 5 s, up to 3 times | The client does not send it again. It reports that the mower did not answer, and the state shows the result |
| Age of a setpoint | A setpoint more than 1 s old by its `time` is dropped, and also one whose age the mower cannot know (§9) | Not checked, and `time` is optional: the clocks of the phone and the mower are not the same. TCP keeps the order. The client sends no new setpoint while an earlier one waits in its send buffer |
| Setpoints stop | After 0.4 s the motors and the blade stop (§9) | The same |
| Connection counts as lost | After 10 s without the server (§4.2) | When the WebSocket closes, or after 5 s without a message from the client (§17.5) |
| Lost while it controls the mower | `path` pauses, `recording` ends in `manual`, and `manual` stays (§7.1) | The motors and the blade stop, and the mode becomes `idle`. This also ends a `follow` |
| Lost while the other side controls the mower | Nothing changes | Nothing changes |
| Telemetry | At the periods of the catalogue (§7.2) | 5 times per second in every mode (§17.3) |
| Monitor streams | End when the server link is lost | End when the direct link is lost |
| Logs and crash reports | Sent (§19) | Not sent. The command `log_level` works |

Both connections get every change of the state, the events and the telemetry, whoever is in control.

**Who may send what.** A command that §8 allows in `any` mode does not depend on who is in control. The same holds for `clear_fault` and `cert`. Every other command from the side that is not in control fails with `not_in_control` (§17.4). In `idle` and `fault` no side is in control, so there both sides can send every command that the mode allows.

**Which error comes first.** When more than one error applies, the mower answers with the first of these: `bad_request` for a missing or invalid `id`, `unknown_cmd`, `bad_request` for a parameter, `no_clock` or `expired`, `busy`, `not_in_control`, `wrong_mode`, then the errors of the command itself.

## 6. Firmware update

`ota` (§8) updates the autopilot's image, communications included. The gateway board is not updated over the network: it is flashed over USB.

1. The autopilot acks `accepted` and downloads the image over `mower/<name>/fw/…` (§12). `file` defaults to `<version>.bin`.
2. It stops the motors and the blade, checks the image (its SHA-256, project, chip, version against `version`, and `size` when given), then restarts into it. The command id is kept across the restart.
3. When the new image runs and has reached the server, it confirms itself and sends the final ack `done` with the result `{"version", "previous", "partition"}`.
4. If the new image does not get that far, the autopilot starts the old image again and sends the final ack `failed` with the error `rolled_back`.

Images have no signature: who controls the server can drive the mower anyway. The checks are against damaged and wrong files.

While an update runs, the autopilot answers every other command with `busy`, except `stop` (which cancels the update before the restart), `monitor_start` / `monitor_stop` and the commands that read the condition (§8.1).

| `error` | When |
|---|---|
| `same_version` | That version is already running |
| `download_failed` | The download did not complete (§12) |
| `bad_image` | The image is not valid: damaged, or wrong project, chip or version |
| `bad_size` | `size` was given and does not match |
| `low_signal` | The signal is too weak to start |
| `rolled_back` | The new image started but did not confirm; the old one runs again |

## 7. Autopilot state, telemetry and events

### 7.1 `mower/<name>/state`

Retained. Published when the server link comes up (§4.2) and when a field changes. It changes on transitions only; progress is in telemetry.

`mower/<name>/status` is plain text `online` or `offline`, retained: `online` is published after every connect, `offline` is the last will. It says whether the mower is reachable. The server treats `mower/<name>/state` as out of date while `mower/<name>/status` is `offline`.

```json
{
  "protocol": "0.7",
  "boot": 57,
  "firmware": "0.1.0",
  "previous": null,
  "partition": "ota_0",
  "mode": "path",
  "control": "server",
  "paused": null,
  "path": "p-2031",
  "recording": null,
  "fault": null,
  "speed_limit": { "max": 1.0, "transit": 0.8, "edge": 0.3, "fill": 0.5, "manual": 0.8 },
  "cert_until": 1802426000,
  "time": 1794650000.00
}
```

| Field | Type | Values |
|---|---|---|
| `protocol` | string | Contract version the autopilot implements |
| `boot` | number | Boot counter (§4.1) |
| `firmware` | string | Running version |
| `previous` | string or null | The version that ran before the last update; null if there was none |
| `partition` | string | The running slot |
| `time` | number or null | When the message was made (§4.1) |
| `mode` | string | See the table below |
| `control` | string or null | Who controls the mower: `server`, `link` (the direct link) or null in `idle` and `fault` (§17.4) |
| `paused` | string or null | In `path` mode: null while driving, or why the path stands still: `command`, `link` or `fix` |
| `path` | string or null | The path id while a path file runs (§11); null for a `follow` path and outside `path` mode |
| `recording` | string or null | The session id in `recording` mode |
| `fault` | object or null | `{"code", "message"}` in `fault` mode |
| `speed_limit` | object | The speed limits in m/s: `max`, `transit`, `edge`, `fill`, `manual` (see Speed limits below) |
| `cert_until` | number or null | When the stored certificate of the direct link ends (§17.6), a whole number in Unix time. Null while none is stored |

| `mode` | Meaning |
|---|---|
| `idle` | Stopped, blade off |
| `manual` | Follows the live-driving stream (§9) |
| `recording` | As `manual`, and streams border points (§10) |
| `path` | Follows a path: a path file (§11) or a `follow` command |
| `fault` | Stopped, blade off, refuses motion |

Which command is allowed in which mode, and where it leads, is one table in §8.

**Blade.** The blade runs only after an explicit instruction: the `blade` command in `manual` and `recording`, or a path whose type says so: the segment types `edge` and `fill` run the blade, `transit` does not (§11). It switches off on every mode change, on `stop`, whenever a path is paused, on a live-driving timeout (§9) and when the server link is lost. While the direct link controls the mower, the loss of the server link changes nothing (§17.5). When a paused path continues (by `resume`, or by itself after a pause for the fix), the blade returns to what the path says at that place: the type of the segment in a path file, the command's `type` in `follow`. In every other case it never switches on again by itself.

**Blade speed.** The autopilot holds the speed that the command `blade` selected. Under load it adds power, up to 100 %. When 100 % is not enough, the blade runs as fast as it can: that is not a fault. The speed changes with a ramp, also at the start. On a path the firmware selects the speed. `blade_stall` is for a blade that gets power and does not turn. In telemetry, `blade.on` says that the blade is switched on, and `blade.rpm` is the measured speed.

**Speed limits.** The autopilot keeps five limits in m/s and reports them in `speed_limit`: `transit`, `edge` and `fill` for path segments of that type (also in `follow`), `manual` for live driving and recording (§9), and `max` for everything. The speed it drives at is its own decision, never above the limit for what it is doing and never above `max`. A limit of 0 means no limit: a type with 0 is limited by `max` alone, and with `max` at 0 as well the mower may use its full power. The command `speed_limit` (§8) changes any of them at any time, also while a path runs, and the change applies at once. The contract sets no ceiling: these are development controls, and the server may set any value of 0 or above. The limits are kept across restarts; a board that was never told uses its firmware's defaults.

**Fix.** Following a path needs a fixed RTK solution (`rtk_fixed`):

- `follow` and `path_start` are refused with `no_fix` without one.
- When the fix drops below `rtk_fixed` during a path, the autopilot keeps going for a short time that it sets itself (a few seconds). Then it pauses the path (`paused: "fix"`) and publishes the event `path_paused`.
- When `rtk_fixed` returns it continues by itself and publishes `path_resumed`.

**Losing the server link** (§4.2). The mower does not work on its own without the server:

- In `path` mode the autopilot pauses (`paused: "link"`) and publishes the event `path_paused`. It stays paused when the link returns; the server continues it with `resume`. A path that was paused for the fix becomes paused for the link, and `path_paused` is published again with the reason `link`.
- In `recording` it stops recording and goes to `manual`, as after `record_stop`, and publishes the event `recording_stopped` (§10).
- In `manual`, live driving has already stopped by its own timeout (§9).

**Faults.** The autopilot enters `fault` from any mode when it detects one of these: `motor_stall`, `blade_stall`, `internal`. The battery is never a reason for a fault or for a refused command: its voltage and level are information for the user. The autopilot publishes the event `fault`, and a long-running command that was running gets the fault code as its final error. `clear_fault` returns to `idle`; while the cause is still there it fails with the fault code and the mode stays `fault`.

### 7.2 `mower/<name>/telemetry`

Every value the autopilot measures or computes, position included, is a metric from its catalogue (§16). Besides `metrics`, the message has only `time` and `boot` (§4.1).

```json
{
  "time": 1794650000.25, "boot": 57,
  "metrics": {
    "position.lat": 54.68712345, "position.lon": 25.27965432,
    "position.heading": 271.5, "position.speed": 0.42,
    "gnss.fix": 4, "gnss.sats": 24, "gnss.accuracy": 0.014, "gnss.correction_age": 1.2,
    "path.point": 412, "path.points": 1200,
    "battery.v": 25.3, "battery.a": 4.1, "battery.power": 103.7, "battery.pct": 78,
    "drive.left.speed": 0.41, "drive.right.speed": 0.43, "drive.left.rpm": 52, "drive.right.rpm": 55,
    "blade.on": true, "blade.rpm": 2900
  }
}
```

- A message is sent whenever at least one metric is due, and holds the metrics that are due: each is sent at the period its catalogue entry names, so slow ones (the board's load, every 10 s) are not in every message.
- In `idle` every metric's period is stretched to at least 10 s.
- Metrics that belong together (the position metrics) have the same period and come from the same measurement.
- A value that is not known is `null` (the position without a fix, the path point outside a path).
- While the GNSS module does not answer, `gnss.fix` and `gnss.sats` are `null` too, with all `position` metrics. When it answers and has no position, `gnss.fix` is 0 (`none`) and `gnss.sats` is a number. So a broken module looks different from an antenna without a view of the sky.

The server needs a few values to draw the map, run paths and fill the app's fixed indicators. It asks for them by **key** (§16.4), and the catalogue says which metric answers each key; the metric names themselves are the board's choice.

**Data usage.** The autopilot counts the mobile data, because every byte passes through its network stack:

| Metric | Meaning |
|---|---|
| `usage.total.up`, `usage.total.down` | Bytes on the LTE connection, as counted on the network interface. This is what the SIM's allowance is charged for |
| `usage.ntrip.up`, `usage.ntrip.down` | The caster connection: positions sent, corrections received |
| `usage.mqtt.up.<topic>`, `usage.mqtt.down.<topic>` | One topic's bytes. The topic is named without `mower/<name>/`; a topic outside the device's own tree keeps its full name (`mower/status/server`). Whole MQTT packets are counted (header, topic and payload) |

- "Up" is mower → network, "down" is network → mower.
- They are counters (§16.3): bytes since boot, charted as a rate. The per-topic counters are a family (§16.2): a topic appears once it has carried data.
- `total` is larger than `ntrip` plus the topics: the rest is encryption, connection set-up and keep-alive overhead, which the app shows as "other".
- Maps and paths are the `mower/<name>/path/…` topics, firmware the `…/fw/…` topics, fast charts the `…/monitor` topics, logs the `…/log` topic and crash reports the `…/crash/…` topics.
- These counters and `signal.rssi` are sent every 60 s. For a live view finer than a minute, the counters can be sampled on demand (§15).

### 7.3 `mower/<name>/event`

Things that happen without a command. Command results are acks, not events.

```json
{ "time": 1794650020.03, "boot": 57, "seq": 14, "event": "fault", "code": "motor_stall", "message": "Left wheel does not turn" }
```

Every event has `time`, `boot` and `seq`. `seq` counts the events since boot, from 0. The server drops an event whose `boot` and `seq` it has already seen.

| `event` | Extra fields | When |
|---|---|---|
| `boot` | `firmware` (string), `reason` (string: a reset reason from §8.1) | The autopilot started |
| `fault` | `code` (string), `message` (string) | Entered `fault` (§7.1) |
| `fault_cleared` | | Left `fault` |
| `fix_lost` | `fix` (string: a fix name from §16.4) | The fix dropped below `rtk_fixed` |
| `fix_regained` | `fix` (string) | The fix returned to `rtk_fixed` |
| `drive_timeout` | | The live-driving stream timed out (§9) |
| `path_paused` | `reason` (string: `link` or `fix`) | The autopilot paused a path by itself (§7.1) |
| `path_resumed` | `reason` (string: `fix`) | The autopilot continued a path by itself |
| `recording_stopped` | `reason` (string: `link`), `session` (string), `index` (number) | Recording ended because the server link was lost; `index` is the number of points taken, as in the result of `record_stop` |

## 8. Autopilot commands

This table is the autopilot's whole state machine, and it holds for every connection. §5.1 lists the commands that work on one connection only. A command sent in a mode that is not listed for it fails with `wrong_mode`.

| `cmd` | Parameters | Allowed in | Ends in | Long-running | Notes |
|---|---|---|---|---|---|
| `stop` | | any | `idle`; `fault` stays `fault` | | Motors and blade off. Ends a running path, recording or update |
| `manual_start` | | `idle` | `manual` | | |
| `manual_stop` | | `manual` | `idle` | | |
| `blade` | `on` (bool), `rpm` (number) | `manual`, `recording` | unchanged | | `on: true` needs `rpm`, the speed to hold, from 0 to 3000 (§7.1, Blade speed). With `on: true` while the blade runs, the speed changes and the blade does not stop. At `rpm` 0 the blade is switched on and stands still. A missing `rpm`, or one that is not a number from 0 to 3000, fails with `bad_request` and changes nothing. `on: false` ignores `rpm`. Fails with `failed` while no valid setpoints arrive (§9) |
| `cert` | `part`, `parts` (numbers), `data` (string) | `idle`, `fault` | unchanged | | Gives the mower a new certificate for the direct link. Only over that link (§5.1). §17.6 |
| `speed_limit` | `limits` (object) | any | unchanged | | Sets one or more speed limits (§7.1). `limits` has one or more of `max`, `transit`, `edge`, `fill`, `manual` with a number in m/s (0 for no limit), or `null` for the firmware's default; limits not named stay as they are. Applied together and at once. An unknown name or a value that is not allowed fails with `bad_request` and changes nothing. Result: the `speed_limit` object as it now is |
| `follow` | `points`, optional `reverse` (bool), `type` (string) | `idle`, `manual` | `path`, then back to the mode it came from | yes | Drives through 1–100 points in order; one point is "go to". `reverse: true` drives backwards without turning round. `type` is a segment type (§11) and is `transit` unless given; an unknown type fails with `bad_request`. Error: `no_fix` |
| `record_start` | `session`, optional `spacing` (number, metres) | `idle`, `manual` | `recording` | | §10 |
| `record_stop` | | `recording` | `manual` | | Result `{"index": <points taken>}` (§10) |
| `path_start` | `path`, `size` (number), `sha256` (string), optional `from_point` (number) | `idle` | `path`, then `idle` | yes | Downloads and follows a path file (§11). Errors: `no_fix`, `download_failed`, `bad_path` |
| `pause` | | `path` | `path` | | The path stands still, blade off (`paused: "command"`). `done` also when already paused |
| `resume` | | `path` | `path` | | Continues a path paused by `command` or `link`. `done` also when not paused. Error: `no_fix` without a fixed solution |
| `clear_fault` | | `fault` | `idle` | | §7.1, Faults |
| `monitor_start` | `session`, `metrics`, `rate`, optional `hold` | any | unchanged | | §15 |
| `monitor_stop` | optional `session` | any | unchanged | | §15 |
| `ota` | `version` (string), optional `file` (string), optional `size` (number, bytes) | `idle` | `idle` | yes | Firmware update over `mower/<name>/fw/…`, §6. Result `{"version", "previous", "partition"}` |
| `restart` | | `idle`, `fault` | | | Acks, then restarts |
| `ntrip_set` | `host` (string), `port` (number), `mountpoint`, `user`, `password` (strings) | any | unchanged | | Stores the caster settings and connects with them at once. The same settings again change nothing (§13). Fails with `failed` while a motor runs (see below) |
| `ntrip_clear` | | any | unchanged | | Removes them; corrections stop. Fails with `failed` while a motor runs (see below) |
| `geometry` | | any | unchanged | | Result: the mower's geometry (Geometry below) |
| `status`, `tasks`, `memory`, `network` | | any | unchanged | | Four commands that read the condition of the mower (§8.1) |
| `log_level` | `level` (string), optional `seconds` (number) | any | unchanged | | Sets which log lines the mower sends (§19.2) |

**`ntrip_set` and `ntrip_clear` while a motor runs.** The mower changes the stored settings only while all motors are off and no test over USB runs. If not, it answers `failed`, and the old settings stay. The reason is that a write to the flash stops both processor cores for a moment, and that can delay the control of the motors. The server keeps in mind that the mower did not take the settings. It sends them again by itself 30 s after its last try, and repeats this until the mower answers `done`. It does the same when it gets no answer. It sends nothing to a mower that is offline. When that mower comes back, its `state` (§7.1) starts the next try.

- A path carries no speed. How fast the autopilot drives is its own decision, below the speed limits (§7.1), which `speed_limit` changes at any time.
- A path that ends by itself gets the final ack `done`; one ended by `stop` gets `cancelled`; one ended by a fault gets the fault code.
- `follow` and `path_start` both make the autopilot follow a path in `path` mode. `follow` carries up to 100 points in the command, has no id and no point numbers, and returns to the mode it came from. `path_start` names a path file (§11), which is downloaded, has numbered points for progress and for continuing, and returns to `idle`.
- `stop` is accepted in every mode.

**Geometry.** The command `geometry` has no parameters. Its result describes the mower in its own frame, in metres. The origin is the reference point (§4). x points forward and y points left.

```json
{ "outline": [[-0.15, 0.1375], [-0.15, -0.1375], [0.205, -0.1375], [0.2675, -0.2], [0.3675, -0.2],
               [0.43, -0.1375], [0.43, 0.1375], [0.3675, 0.2], [0.2675, 0.2], [0.205, 0.1375]],
  "wheels": { "track_width": 0.375, "diameter": 0.30, "width": 0.05 },
  "antenna": [0.18, 0.00],
  "blades": [{ "centre": [0.18, 0.00], "diameter": 0.22 }],
  "cut_width": 0.22 }
```

| Field | Meaning |
|---|---|
| `outline` | The body seen from above: 3 to 32 points `[x, y]` in order around the body |
| `wheels` | The two drive wheels: `track_width` (between the wheel centres), `diameter` and `width`. The wheels sit on the drive axle at y = ±`track_width`/2 |
| `antenna` | The centre of the GNSS antenna, `[x, y]` |
| `blades` | One or more blades: `centre` `[x, y]` and `diameter` |
| `cut_width` | The width of the strip that the blades cut together |

- The values are constants of the firmware. They change only with a firmware update, and no command sets them. The firmware drives with the same values.
- The server asks for the geometry in two cases. It holds no geometry from this mower, or the `firmware` in the state (§7.1) is not the firmware that its geometry came from. A lost answer is asked for again at the next state.
- A mower that answers `unknown_cmd` gets default values on the server. The user can edit them in the app. Values from the mower cannot be edited.
- The server uses `cut_width` and the blades to plan paths, and the outline to draw the mower to scale. The app uses `track_width` to turn a joystick into a setpoint (§9).
- The example holds the values of the mower ([Mower-Hardware](Mower-Hardware#geometry)).

### 8.1 Commands that read the condition

`status`, `tasks`, `memory` and `network` tell how a running mower is, without USB. They have no parameters and change nothing. They work in every mode, on every connection, for both sides, and also while a firmware update runs (§6).

- The whole ack has at most 4096 bytes.
- A value that is not known is `null`. A field is never left out.
- The answer comes from the last measurement, so that a question never disturbs the control of the motors. The load is at most 10 s old, and it is measured at most once per second (§16.5).
- No answer holds a password, a key, a one-time code, an address on the internet, the name of a Wi-Fi client, or an identity of the modem or the SIM card.

**`status`**: is the mower healthy? Mode, fault, versions and control are in the state (§7.1) and not repeated here.

```json
{ "uptime": 86412, "reset": "power_on", "clock": true,
  "temperature": 48.5, "load": [12.0, 31.5],
  "gateway": "rmx-mower-gateway,1.0.0,14d02ee", "log_level": "warning", "crash_report": false,
  "parts": { "motors": true, "gnss": true, "gateway": true, "modem": true, "wifi": true } }
```

| Field | Unit | Meaning |
|---|---|---|
| `uptime` | s | Time since the start, a whole number |
| `reset` | | Why the board started last: a reset reason (below) |
| `clock` | | Whether the clock is set (§4.1) |
| `temperature` | °C | Temperature of the chip |
| `load` | % | Load of core 0 and core 1 |
| `gateway` | | The text of VERSION from the gateway board (§14.3), or null when it is unknown |
| `log_level` | | The log level now (§19.2) |
| `crash_report` | | Whether a crash report waits on the mower (§19.3) |
| `parts` | | Whether each part answers: `motors` (the motor side on I2C), `gnss` (the GNSS module), `gateway` (the gateway board on the bridge link), `modem` (the modem behind it), `wifi` (the C6). Null while it was not asked yet |

Reset reasons, also for `reason` in the event `boot` (§7.3):

| Reason | Meaning |
|---|---|
| `power_on` | The power came on |
| `restart` | The firmware restarted the board: the command `restart`, or an update |
| `crash` | The firmware crashed. A crash report is stored if there was time to write it (§19.3) |
| `watchdog` | A part of the firmware hung, and a watchdog restarted the board. A crash report can be stored then too |
| `brownout` | The supply voltage was too low |
| `usb` | The USB port restarted the board, for example to flash it |
| `other` | Anything else |

**`tasks`**: what does the processor do, and is a stack almost full?

```json
{ "count": 24, "tasks": [
  { "name": "motion", "core": 1, "priority": 20, "cpu": 11.8, "stack_free": 1820 },
  { "name": "control", "core": null, "priority": 10, "cpu": 2.1, "stack_free": 3104 } ] }
```

| Field | Unit | Meaning |
|---|---|---|
| `count` | | How many tasks run |
| `tasks` | | At most 32 tasks, the ones with the least free stack first |
| `name` | | Name of the task, at most 15 characters |
| `core` | | 0 or 1, or null when the task can run on both |
| `priority` | | Priority in FreeRTOS. A higher number goes first |
| `cpu` | % | Share of one core. The idle tasks are in the list too |
| `stack_free` | B | The least free stack since the start |

**`memory`**

```json
{ "internal": { "total": 524288, "free": 201344, "min_free": 180224, "largest": 114688 },
  "psram": { "total": 33554432, "free": 31457280, "min_free": 30408704, "largest": 30932992 },
  "nvs": { "nvs": 62.5, "identity": 18.0 } }
```

| Field | Unit | Meaning |
|---|---|---|
| `internal`, `psram` | B | The internal memory and the external memory: `total`, `free` now, `min_free` (the least since the start) and `largest` (the largest free block) |
| `nvs` | % | How full each settings area of the flash is, by the name of its partition |

**`network`**: which connections are up?

```json
{ "lte": { "up": true, "seconds": 5210, "rssi": -71, "error": null },
  "server": { "up": true, "seconds": 5195, "error": null },
  "ntrip": { "up": false, "seconds": 42, "error": "The caster refused the login" },
  "wifi": { "up": true, "clients": 1, "link": false } }
```

| Field | Unit | Meaning |
|---|---|---|
| `lte` | | The internet connection through the modem. `rssi` is the signal in dBm, read once a minute (§16.5) |
| `server` | | The server link (§4.2) |
| `ntrip` | | The connection to the NTRIP caster (§13). It is up while corrections arrive. Null when no caster settings are stored |
| `up` | | Whether the connection works. For `wifi`: whether the access point is open |
| `seconds` | s | How long it has been up or down, a whole number |
| `error` | | Why it went down or does not come up, at most 100 characters for people. Null when there is no error |
| `clients` | | How many devices are on the Wi-Fi of the mower |
| `link` | | Whether a client uses the direct link (§17) |

## 9. Live driving

The server publishes setpoints on `mower/<name>/drive` about 10 times per second while the user drives. QoS 0, no acks.

```json
{ "seq": 1041, "time": 1794650000.25, "v": 0.5, "w": -0.2 }
```

| Field | Meaning |
|---|---|
| `seq` | Counter that grows by one per setpoint. A setpoint with a `seq` not above the last applied one is dropped |
| `time` | When the server sent it. A setpoint more than 1 s old is dropped (messages delivered in a burst after a stall). The autopilot also drops a setpoint whose age it cannot know: while its own clock is not set, without a `time`, or with a `time` more than 1 s in the future |
| `v` | Forward speed, m/s; negative is backwards. Limited to the `manual` speed limit and to `max` (§7.1) in either direction |
| `w` | Turn rate, rad/s; positive turns left |

- Setpoints are applied only in `manual` and `recording`; elsewhere they are ignored.
- The autopilot forgets the last applied `seq` each time it enters `manual` or `recording` and after a timeout, so the next setpoint is applied whatever its `seq`. The server may start counting anywhere.
- **Timeout:** with no valid setpoint for **0.4 s** the autopilot stops the motors and the blade, stays in its mode, and publishes the event `drive_timeout` once for that stop. The next valid setpoint moves it again. The time starts when the last setpoint arrives. The motors then stop within 0.5 s after the last setpoint left the sender over the Wi-Fi of the mower, and within 1 s over LTE. 0.4 s allows three lost setpoints in a row. This value is final. On the real mower, the longest time was 0.45 s over the Wi-Fi and 0.80 s over LTE ([rmx-mower-autopilot#123](https://github.com/rmx-lt/rmx-mower-autopilot/issues/123)).
- The blade runs only while valid setpoints arrive. While the user does not steer and the blade runs, the sender keeps sending setpoints with `v` and `w` at 0.
- The autopilot clamps `v` and `w` to its limits.

The direct link uses the same commands and setpoints (§17).

## 10. Border recording

The user drives the mower along a border; the autopilot streams the points and the server keeps the draft border and shows it live. The border and every edit of it belong to the server.

**Sessions.** Every `record_start` opens a new session with a new session id chosen by the server, and optionally the spacing in metres (default 0.1). One border can be made of several sessions; the server joins them.

**Points.** The autopilot takes the first point at once, and then one each time it has moved `spacing` from the last one, while its fix is `rtk_fixed` or `rtk_float`. With a worse fix it takes none. Points are numbered from 0 within the session. It publishes them in batches on `mower/<name>/recording`, at most once per second and at most 50 points per message:

```json
{ "session": "r-17", "index": 120, "fix": "rtk_fixed", "time": 1794650000.25,
  "points": [[54.68712345, 25.27965432], [54.68712431, 25.27965440]] }
```

- `index` is the number of the first point in the message.
- `fix` is the worst fix of the batch, as a string: `rtk_fixed` or `rtk_float`. The server takes both into the border and marks the float points.
- `time` is when the message was made.

**Ending.** On `record_stop` the autopilot publishes every point it still holds and then acks with `{"index": n}`, where `n` is the number of points taken in the session. The server has the whole session when it holds the points 0 to `n − 1`.

**What the server does with what arrives:**

- A point number it already holds in that session is a repeat: ignored.
- A missing range is a gap. Lost points are not sent again; the server shows the gap, and the user can rewind past it and drive it again.

**Rewind** is done by the server with existing commands:

1. `record_stop`, and wait until the whole session has arrived.
2. `follow` along the last points in reverse order with `reverse: true`. A `follow` takes at most 100 points (10 m at the default spacing), so a longer rewind is several commands.
3. Cut those points from the draft.
4. `record_start` with a new session.

**Losing the server link** stops recording (§7.1): the session ends as after `record_stop`, and the event `recording_stopped` reports the number of points. Nothing is recorded while offline. Points taken before the loss arrive if the link returns while the gateway still holds them (§14.2). The user continues with a new session.

## 11. Paths

A path is what the mower follows: segments of points, each with a type. A short path fits in a `follow` command (§8, up to 100 points). A longer one is a **path file**: the autopilot downloads it and follows it. This section is about path files.

A path is all the mower knows. What is mown, when, and how far a planned mowing run got is a **job**: the server's record, which the mower never sees. The server turns a job into one or more paths.

Today the server plans every path. Later the mower is to plan its own path from the zones the server sends, and to send the planned path to the server, where it is shown as a preview before mowing starts. That needs a zone file and a transfer from the mower to the server, which this version does not have; `path_start` stays for paths planned by the server.

1. The server sends `path_start` with the path id, the file's `size` in bytes and its `sha256` (64 lower-case hex characters).
2. The autopilot acks `accepted`, enters `path` mode with the path id in its state, and downloads the file `<path>.json` over `mower/<name>/path/…` (§12). It may skip the download when it still holds a file with that hash.
3. It checks the file against `size` and `sha256` from the command and parses it. A mismatch or a file it cannot use ends the command with `bad_path`; a download that does not complete, with `download_failed`.
4. It drives to the starting point with the blade off, then follows the segments in order. The way to the first point of every segment is driven with the blade off.
5. The final ack is `done` with `{"points": n}`, where `n` is the number of points in the path, and the mode returns to `idle`.

Pauses (by command, lost link or lost fix, §7.1) also apply during the download: it waits and then continues.

**Point numbers.** The points of a path file are numbered from 0 in file order through all segments. Every point counts, also a segment's first point when it repeats the last point of the segment before.

- The metric linked to the key `path.point` (§16.4) is the number of the last point reached; null before the first one. When the last point of the path is reached, the autopilot publishes telemetry with that number before it leaves `path` mode, so the server sees the path complete.
- The metric linked to the key `path.points` is the number of points in the path file, known once the file is parsed; null before that and outside a path file. With `path.point` it gives the progress as a fraction.
- `from_point` is the number of the first point to drive to; it defaults to 0. To continue a path after a failure or a `stop`, the server sends `path_start` again with `from_point` set to the last point reached plus one.

The path file is JSON, at most 1 MiB:

```json
{
  "path": "p-2031",
  "segments": [
    { "type": "transit", "points": [[54.68712345, 25.27965432], [54.68713001, 25.27966010]] },
    { "type": "edge",    "points": [[54.68713001, 25.27966010], [54.68719876, 25.27966020]] },
    { "type": "fill",    "points": [[54.68719876, 25.27966020], [54.68719880, 25.27990000]] }
  ]
}
```

- `path` is the path id and must equal the id in the command.
- Every segment has a `type`. The type says what the segment is for, and the blade follows from it; there is no separate blade field.

| `type` | Blade | What it is |
|---|---|---|
| `transit` | off | Driving between places: to the start, between zones, back at the end |
| `edge` | on | A pass along the border of a mowing zone or around a no-go zone. It needs the tightest accuracy |
| `fill` | on | The stripes that cover the inside of a zone, with the turns between them |

- A file with a type the autopilot does not know ends the command with `bad_path`: it never guesses, because a wrong guess could run the blade.
- The file carries no speed: each type has its own speed limit on the mower (§7.1).
- There is at least one segment, and every segment has at least one point.

The server checks every path against the map's zones before sending it: the autopilot has no map to check against.

## 12. Chunk transfer

Firmware images and path files are downloaded as binary chunks over MQTT, pulled by the board that needs them. This section is the whole definition; the server's implementation is described in [Server-App](Server-App#firmware-over-mqtt).

Two topic sets use it. In each, the board publishes requests on `req`, and the server answers with a binary chunk on `chunk` or a JSON error on `res`:

| Topics | Who asks | Files | File name |
|---|---|---|---|
| `mower/<name>/fw/req`, `chunk`, `res` | Autopilot | Autopilot images | `<version>.bin` |
| `mower/<name>/path/req`, `chunk`, `res` | Autopilot | Path files | `<path>.json` |

The server keeps the two sets of files apart: a request on one topic set can only reach that set's files. A file name is 1–128 characters of `[A-Za-z0-9._-]`, never a directory path. A firmware image is at most 32 MiB, a path file 1 MiB.

### 12.1 Request

```json
{ "request_id": "c0", "file": "1.2.3.bin", "chunk": 0 }
```

| Field | Rule |
|---|---|
| `request_id` | An id (§4), new for every request |
| `file` | The file name |
| `chunk` | The chunk number, from 0 |

### 12.2 Chunk

The answer is one binary MQTT payload: a 64-byte header, then the chunk's bytes. Integers are little-endian.

| Offset | Size | Field |
|---|---|---|
| 0 | 4 | Magic `RMFW` (bytes `52 4D 46 57`) |
| 4 | 1 | Header version, `1` |
| 5 | 1 | Flags, `1` |
| 6 | 2 | Header length, `64` |
| 8 | 4 | Chunk number |
| 12 | 4 | Number of chunks in the file |
| 16 | 4 | File size, in bytes |
| 20 | 2 | Chunk length: how many bytes follow the header |
| 22 | 2 | Reserved, `0` |
| 24 | 8 | The first 8 bytes of SHA-256 over the `request_id` |
| 32 | 32 | SHA-256 of the whole file, raw bytes |
| 64 | chunk length | The chunk |

- A chunk is **4096 bytes**; only the last one of a file is shorter. An empty file is one chunk of length 0.
- Every chunk carries the file's size, chunk count and hash, so a download can start or continue at any chunk.
- The board drops a chunk whose fixed fields are wrong, whose length does not fit the payload, or whose request-id hash is not that of its open request.

### 12.3 Errors

```json
{ "request_id": "c3", "error": { "code": "not_found", "message": "no such file" } }
```

| `code` | When |
|---|---|
| `bad_request` | Not a request, a file name that is not allowed, or a chunk number past the end |
| `not_found` | No such file in that set |
| `internal` | The server could not read the file, or it is too large |

`request_id` is empty when the request's own id was missing or not valid.

### 12.4 Flow

- A board has **one request open per topic set**. The server answers requests on different sets side by side.
- The board waits **10 s** for the answer. Then it asks for the same chunk again with a new `request_id`, up to 5 times in a row. The error `internal` counts as no answer, because a server that shuts down can send it. After the last try, or on any other error answer, the download has failed and the command that started it ends with `download_failed`.
- When the whole file is there, the board compares its SHA-256 with the one in the chunks.
- The server runs one download per mower at a time where it can: the LTE modem carries about 11 KB/s in total (§15).

## 13. Corrections (NTRIP)

The RTK receiver needs a correction stream from an NTRIP caster. The NTRIP client (NTRIP version 1) runs on the autopilot, with its own TCP connection to the caster over LTE. That connection has no encryption. Corrections do not pass through MQTT or the server, so positioning keeps working while the server is down.

- **Settings** (host, port, mount point, user, password) are stored on the autopilot and set with the autopilot command `ntrip_set` (§8). They survive restarts, so the server sends them once per mower and again when they change. The mower uses new settings at once. The same settings again change nothing. While a motor runs, it does not take them, and the server sends them again every 30 s until it does (§8). The password is never reported back.
- **Position to the caster:** the client sends the receiver's GGA sentence to the caster with the request and then every 10 s. A network caster such as LitPOS needs it to keep sending corrections. A GGA sentence without a position does not count: the client does not connect until the first one with a position. When the receiver loses its position later, the client sends the last one that had a position, so that the corrections go on.
- **Corrections to the receiver:** the client passes only whole RTCM 3 messages with the right checksum to the receiver, unchanged. It drops all other bytes. The reason is that the connection has no encryption, and the receiver obeys text commands on the same wire. A caster with another format than RTCM 3 does not work with the mower.
- **End of a connection:** the client closes the connection when the caster does not answer within 15 s, or when no correction arrives for 30 s.
- **Pause before the next connection:** a caster can block a client that connects too often. So each pause is twice as long as the one before, up to a limit:

  | Why the connection ended | First pause | Longest pause |
  |---|---|---|
  | The connection was lost, did not open, or got no corrections or an unknown answer | 10 s | 5 minutes |
  | The caster refused the login, or does not know the mount point | 10 minutes | 60 minutes |

  The pauses start again from the first one after a connection that had corrections for 2 minutes, and after new settings.
- **Reporting:** the result is in telemetry (`gnss.fix`, `gnss.correction_age`). The command `network` (§8.1) says whether corrections arrive, and why not.

## 14. Bridge link (UART)

The gateway board is a modem bridge. It carries the serial line of the SIM7600G-H modem to the autopilot unchanged. When the autopilot asks, it sets the modem pins and the LED. The autopilot runs esp_modem, CMUX, PPP and everything above them. For the autopilot, the modem is as if on its own UART. The gateway does not read the modem bytes, holds no secrets and has no MQTT connection.

The link is one UART with TX and RX only: 921600 baud, 8N1, no RTS/CTS. Gateway GPIO23 (UART2 TX) goes to autopilot GPIO33, gateway GPIO19 (UART2 RX) comes from autopilot GPIO32. The wiring is in [Mower-Hardware](Mower-Hardware). The design of the gateway is in `.espstack/architecture/` of [rmx-mower-gateway](https://github.com/rmx-lt/rmx-mower-gateway).

**Verified on hardware on 2026-12-15:** the wire between the two boards carries 921600 baud in both directions without a lost byte. The messages `0x01` to `0x08` and the flow control work with the real modem. A test program on the P4 board took the place of the autopilot firmware ([results](Mower-Gateway-Tools#results-2026-12-15)).

**Verified on 2026-12-22 and 2026-12-23 with the autopilot firmware** of the draft [rmx-mower-autopilot PR 105](https://github.com/rmx-lt/rmx-mower-autopilot/pull/105): the version question gets the answer `rmx-mower-gateway,1.0.0,0900cd4`, and 99200 bytes go to the modem and come back without a wrong byte.

### 14.1 Frames

A frame on the wire is `COBS(channel | payload | CRC)`, then one `0x00` byte.

| Field | Size | Value |
|---|---|---|
| `channel` | 1 | `0x01` modem channel (§14.2), `0x02` control channel (§14.3) |
| `payload` | 1–251 | The bytes of the channel |
| `CRC` | 2 | CRC-16/CCITT-FALSE over `channel` and `payload`, little-endian: polynomial `0x1021`, initial value `0xFFFF`, no reflection, no final XOR. The check value of `123456789` is `0x29B1` |

- Before COBS, a frame has at most 254 bytes. COBS then adds exactly one byte. A frame on the wire has at most 256 bytes, about 2.8 ms at 921600 baud.
- The receiver drops a frame with one of these faults: not valid COBS, fewer than 4 or more than 254 bytes after decoding, a bad CRC, an unknown channel. It skips an empty frame (two `0x00` bytes in a row).
- Each side sends control frames before modem frames, so a long run of modem bytes cannot hold back a PAUSE.

### 14.2 Modem channel

The payload is modem bytes, in order and unchanged: AT commands, CMUX and PPP alike. The sender splits them into frames wherever it likes.

- Gateway → autopilot: the bytes the modem sends. The gateway sends them within 5 ms after the modem sent them.
- Autopilot → gateway: the bytes for the modem. The gateway writes them to the modem UART in order.
- The gateway's UART to the modem runs at 115200 baud, 8N1, with no flow control (the board has no RTS/CTS to the modem). The autopilot must not change the modem's baud rate (`AT+IPR`).

### 14.3 Control channel

The first byte of the payload is the message type. The rest is its body. Numbers are little-endian.

| Type | Name | Direction | Body |
|---|---|---|---|
| `0x01` | STARTED | gateway → autopilot | Empty |
| `0x02` | STATUS_GET | autopilot → gateway | Empty |
| `0x03` | STATUS | gateway → autopilot | One byte of levels: bit 0 STATUS (input from the modem), bit 1 PWRKEY, bit 2 FLIGHT, bit 3 DTR, bit 4 LED |
| `0x04` | PIN_SET | autopilot → gateway | Pin (1 byte: `1` PWRKEY, `2` FLIGHT, `3` DTR), level (1 byte: `0` low, `1` high) |
| `0x05` | PWRKEY_PULSE | autopilot → gateway | Time in milliseconds (2 bytes, 1–5000). The gateway sets PWRKEY high for that time, then low |
| `0x06` | LED_SET | autopilot → gateway | Level (1 byte: `0` off, `1` on) |
| `0x07` | PAUSE | gateway → autopilot | Empty (§14.4) |
| `0x08` | RESUME | gateway → autopilot | Empty (§14.4) |
| `0x09` | VERSION_GET | autopilot → gateway | Empty |
| `0x0A` | VERSION | gateway → autopilot | The gateway firmware as ASCII text: `<name>,<version>,<commit>` (Version below) |

- The pin levels are the levels of the gateway's GPIOs. What a level does to the modem (power, flight mode, sleep) is in [Mower-Gateway-SIM7600](Mower-Gateway-SIM7600).
- The gateway sends STATUS in three cases: on STATUS_GET, on a change of the STATUS input, and after a PIN_SET, a LED_SET or the end of a PWRKEY_PULSE. The commands that set something (PIN_SET, PWRKEY_PULSE, LED_SET) have no other answer. The autopilot reads the result from STATUS.
- The gateway drops a message of an unknown type, with a body of the wrong length, or with a value out of range. A PIN_SET or PWRKEY_PULSE for PWRKEY that arrives during a pulse is dropped too.

**Version.** The gateway answers each VERSION_GET with one VERSION. It never sends VERSION without a question. The text has three fields with a comma between them:

| Field | Value |
|---|---|
| `<name>` | The name of the firmware, always `rmx-mower-gateway` |
| `<version>` | The version of the firmware, for example `1.0.0` |
| `<commit>` | The git commit of the build: its first 7 or more hex digits in lower case. A build with changes that are not committed adds `-dirty`, for example `14d02ee-dirty`. A build that cannot read the commit sends `unknown` |

- The text has at most 96 characters, all printable ASCII. No field is empty or contains a comma. The text has no zero byte and no line break at its end: the length of the frame gives its length.
- The text holds no identifier of the modem or the SIM card.

Example: a gateway with version 1.0.0, built from the commit `14d02ee`. The bytes are the whole frames on the wire (§14.1), with COBS, the CRC and the `0x00` at the end.

```text
VERSION_GET   05 02 09 44 EA 00
VERSION       24 02 0A 72 6D 78 2D 6D 6F 77 65 72 2D 67 61 74 65 77 61 79 2C
              31 2E 30 2E 30 2C 31 34 64 30 32 65 65 99 F0 00
              = rmx-mower-gateway,1.0.0,14d02ee
```

### 14.4 Flow control

The modem UART carries about 11.5 KB/s in each direction, the bridge link about 92 KB/s. So the autopilot can send modem bytes faster than the gateway can pass them on.

- **Autopilot → gateway.** The gateway has a buffer for the bytes to the modem. When only 2048 bytes of it are still free, the gateway sends PAUSE. When the buffer is half empty again, it sends RESUME. After a PAUSE, the autopilot sends no modem frame until it gets RESUME. Control frames are never paused. If the autopilot stops within 1024 bytes after the PAUSE arrives, no byte is lost.
- **Gateway → autopilot.** The modem cannot be paused, so there is no flow control in this direction. The gateway keeps the modem's bytes in its buffer until the link can carry them, and the autopilot reads the link at full speed.

### 14.5 Start and restart

- At start, the gateway puts the modem pins in the safe state. It never pulses PWRKEY by itself, so the modem keeps running when the gateway restarts. Safe state: PWRKEY low, FLIGHT high (radio on), DTR low (modem awake), LED off.
- Then the gateway sends STARTED. Bytes that were in the gateway's buffers before the restart are gone, and the link is not paused.
- The autopilot sends STATUS_GET after it starts and after every STARTED, because it may have missed the STARTED of a gateway that started first.
- The autopilot also sends VERSION_GET after it starts and after every STARTED, because the gateway can have new firmware after a restart. It then forgets the version that it had.
- The autopilot waits 1 s for VERSION. Without an answer it asks again, 3 times in total. A new STARTED begins the 3 tries again.
- No answer after 3 tries means that the gateway has a firmware from before this command, which drops the unknown message. The autopilot then reports the version as unknown and stops asking until the next start or STARTED. A VERSION that is not in the form of §14.3 also counts as no answer.
- The version is only information. The modem works the same with every version and without an answer: the autopilot does not wait for VERSION before it uses the modem, and never refuses a gateway because of it.

## 15. Monitor

Telemetry is at most once per second (§7.2). For values that change fast (battery voltage and current, wheel and blade speed, data usage) the user can ask for a short, fast stream of chosen values, for example to watch a chart. It runs beside any mode and changes nothing about how the mower drives. It is never stored on the mower and never sent unless asked for.

The autopilot offers it on `mower/<name>/cmd` and `mower/<name>/monitor`, for the values of its catalogue.

**Start.** `monitor_start` on the board's `cmd` topic:

```json
{ "id": "c-91b0", "cmd": "monitor_start", "session": "m-3", "metrics": ["battery.v", "battery.a"], "rate": 100, "hold": 10 }
```

| Field | Rule |
|---|---|
| `session` | An id (§4) chosen by the server |
| `metrics` | One or more metric names from the board's catalogue (§16). A member of a family is named in full (`usage.mqtt.up.telemetry`); the family name with `*` is not accepted |
| `rate` | Samples per second. It must be one of the `rates` of every metric asked for |
| `hold` | Seconds the stream runs without being extended; default 10, at most 60 |

At most 16 streams run side by side, each with its own session, metrics, rate and hold. There is also a limit for the total: the sum of `metrics × rate` over all running streams may not exceed the board's **budget**: 400 values per second. Every `monitor_start` ack reports it in its `result`, on success and on failure, so the app can show what is left. From the autopilot:

```json
{ "id": "c-91b0", "cmd": "monitor_start", "ok": true, "state": "done", "result": { "budget": 400, "used": 200 }, "time": 1794650012.01 }
```

Errors: `bad_request` for an unknown metric, a rate a metric does not offer, or for a running session id with different metrics or rate; `over_budget` when the stream does not fit, or when 16 streams run.

**Keeping it alive.** The stream ends by itself `hold` seconds after the last `monitor_start`. While the user is watching, the server or the client of the direct link sends `monitor_start` again with the same session (and a new command id) every few seconds; that extends the stream without restarting the sample index. A stream also ends on `monitor_stop`. It belongs to the connection that started it: its samples go only there, and it ends when that connection is lost (§5.1). Nothing is kept back for later.

- `monitor_stop` with a session that is not running is `done`.
- `monitor_stop` without a session stops every stream of the connection that sent it. The two connections share the budget, and their session ids are separate.
- A session id may be used again after its stream has ended; the sample index starts from 0.

**Data.** The board publishes each stream's samples on its `monitor` topic, QoS 0, one message per stream every 0.2 s (or every sample, when samples are further apart than that):

```json
{ "session": "m-3", "index": 1200, "time": 1794650012.000, "rate": 100,
  "metrics": ["battery.v", "battery.a"],
  "samples": [[25.31, 4.10], [25.30, 4.12], [25.30, 4.15]] }
```

- `index` is the number of the first sample in the message, counted from 0 within the session, so a lost message shows as a gap.
- `time` is when the first sample was taken; sample `k` of the message was taken at `time + k / rate`.
- Each sample is an array with one value per metric, in the order of `metrics`.

Counters (data usage) are sent as the running count, not as a rate, exactly as in telemetry. A monitor stream is itself traffic and shows up in the usage counters.

The budgets exist because of bandwidth: 400 values per second are about 3 KB/s, on top of telemetry and corrections, and the LTE modem's serial link carries about 11 KB/s.

## 16. Metrics

What a board measures is not fixed by this page. Each board publishes a **catalogue** of its metrics; telemetry (§7.2) and monitor streams (§15) carry values by the names in it. The server stores every metric as a time series by name, and the app builds its charts, units, ranges and warning colours from the catalogue. A new metric is a firmware change only.

Every measured or computed value is a metric, and every metric is in the catalogue. What the server itself depends on is a short list of **keys** (§16.4): the server's side of the interface. A catalogue entry may name the key its metric answers. A metric without a key is only stored and shown.

State (§7.1), events (§7.3) and recorded border points (§10) are not metrics: they are not measurements over time but facts, so they keep their own reliable messages (§4.3).

### 16.1 Catalogue topics

`mower/<name>/metrics/<part>`, retained, QoS 1. A board publishes its catalogue when the server link comes up (§4.2).

The catalogue is split into parts so that each message fits 4096 bytes; normally one part per group, where a metric's group is its name up to the first dot (`battery`, `drive`, `system`, `usage`). A part name is 1–32 characters of `[a-z0-9_-]`. The part `index` lists the others:

```json
{ "revision": 12, "parts": ["battery", "drive", "blade", "position", "gnss", "path", "system"] }
```

```json
{
  "revision": 12,
  "label": "Battery",
  "metrics": [
    { "name": "battery.v", "label": "Battery voltage", "description": "Voltage measured at the battery terminals.",
      "unit": "V", "kind": "gauge", "type": "number", "period": 1, "rates": [10, 20, 50, 100], "chart": true,
      "min": 18, "max": 29.4, "low": 21, "decimals": 2 },
    { "name": "battery.pct", "key": "battery.level", "label": "Battery level", "description": "Charge left, estimated by the autopilot.",
      "unit": "%", "kind": "gauge", "type": "number", "period": 10, "rates": [], "chart": true,
      "min": 0, "max": 100, "low": 20, "decimals": 0 }
  ]
}
```

- `revision` is a whole number the board changes whenever its catalogue changes. The index and every part carry it.
- The server uses a board's catalogue once it holds the index and every part the index lists, all with the index's revision. Until then it keeps the catalogue it had. Retained parts that the index does not list are ignored, so a part that a newer firmware no longer has does no harm.
- `label` in a part is the display name of its group.

### 16.2 Entry fields

| Field | Required | Meaning |
|---|---|---|
| `name` | yes | The id used in telemetry and monitor requests: parts of `[a-z0-9_]` joined by dots; the first part is the group. Stable: a name never changes its meaning |
| `key` | no | The server key this metric answers (§16.4) |
| `label` | yes | Display name, English |
| `description` | yes | One or two sentences for a tooltip, English |
| `unit` | yes | The unit as the app shows it, free text: `V`, `A`, `W`, `%`, `rpm`, `m/s`, `°C`, `B`, `dBm`, `degrees`; empty for none |
| `kind` | yes | `gauge` or `counter` (§16.3) |
| `type` | yes | `number`, `bool` or `enum` |
| `period` | yes | Seconds between values in telemetry outside `idle` (in `idle`: at least 10 s, §7.2); `0` means the metric is not in telemetry, only in monitor streams |
| `rates` | yes | Monitor rates the metric offers, samples per second; empty when it cannot be monitored |
| `chart` | yes | `true` or `false`: whether the app offers the metric in its chart picker (a latitude is not something to chart). It limits nothing else: the metric is still sent, stored and usable through its key |
| `min`, `max` | no | Expected range, for chart axes and gauges |
| `low`, `high` | no | Warning levels: the app marks a value below `low` or above `high`. For display only; the board raises its own events and faults (§7.3) |
| `decimals` | no | Digits after the decimal point to show |
| `values` | for `enum` | The names of the values, in order; the metric's value is an index into this list, from 0 |

**Families.** A name ending in `.*` describes a set of metrics that share everything but the last part, which is only known while running: `usage.mqtt.up.*` covers one counter per MQTT topic (`usage.mqtt.up.telemetry`). Only that last part may contain any characters but a dot. A member appears in telemetry once it has data, and the app lists the members it has seen.

### 16.3 Gauges and counters

- A **gauge** is a value at a moment (a voltage, a speed). It is charted as it is.
- A **counter** only grows: it counts something since the board started (bytes sent, dropped frames). It is charted as its rate of change, in its unit per second. A new `boot` value in the telemetry message (§4.1) means every counter started again from 0. Because a counter carries the whole count, a lost message loses nothing.
- A counter that has not changed since it was last sent may be left out of a telemetry message.

### 16.4 Keys

The list of values the server and the app use by themselves. It is the interface a mower has to satisfy: for every key, one metric of the mower names it in its catalogue entry (`key`). The list is kept short; a key is added only when the server or the app starts to depend on a value.

| Key | Type, unit | The server or app uses it for |
|---|---|---|
| `position.lat` | number, degrees | The mower on the map (§4) |
| `position.lon` | number, degrees | The mower on the map (§4) |
| `position.heading` | number, degrees | The mower's direction on the map. The receiver has one antenna, so the first heading comes from movement. It is null from a start until the mower first drives forward or backward. After that, the wheel encoders keep it while the mower stands or turns on the spot |
| `gnss.fix` | enum: `none`, `single`, `dgps`, `rtk_float`, `rtk_fixed` (values 0–4) | Whether the position can be trusted. Null while the GNSS module does not answer (§7.2) |
| `path.point` | number | Progress along a path and where to continue (§11) |
| `path.points` | number | The length of the path, for progress as a fraction (§11) |
| `battery.level` | number, % | The battery indicator |
| `blade.on` | bool | The blade indicator |
| `signal.strength` | number, dBm | The signal indicator |

Rules:

- A key is linked by exactly one metric of the catalogue.
- The metric has the key's type and unit; the server converts nothing. For an enum key, the metric's `values` are the key's values in the same order.
- Metrics whose keys belong together (`position.lat`, `position.lon`, `position.heading`, `gnss.fix`; `path.point`, `path.points`) have the same period and come from the same measurement.
- The server reads the links from the catalogues it uses (§16.1). A key that no metric links, or that more than one links, counts as not linked: the app reports it, and what depends on it is not shown.

### 16.5 Metrics of the firmware

For orientation: the published catalogues are what counts, and the server never reads this table. Ranges, warning levels and decimals are set in the firmware. Period is seconds between values in telemetry; rates are samples per second on demand (§15); chart says whether the app offers the metric in its chart picker.

| Catalogue | Name | Key | Type | Unit | Kind | Period | Monitor rates | Chart |
|---|---|---|---|---|---|---|---|---|
| Autopilot | `position.lat` | `position.lat` | number | degrees | gauge | 1 | 10 | no |
| Autopilot | `position.lon` | `position.lon` | number | degrees | gauge | 1 | 10 | no |
| Autopilot | `position.heading` | `position.heading` | number | degrees | gauge | 1 | 10 | no |
| Autopilot | `position.alt` | | number | m | gauge | 1 | 10 | yes |
| Autopilot | `position.speed` | | number | m/s | gauge | 1 | 10 | yes |
| Autopilot | `gnss.fix` | `gnss.fix` | enum | | gauge | 1 | 10 | yes |
| Autopilot | `gnss.sats` | | number | | gauge | 1 | | yes |
| Autopilot | `gnss.accuracy` | | number | m | gauge | 1 | 10 | yes |
| Autopilot | `gnss.correction_age` | | number | s | gauge | 1 | | yes |
| Autopilot | `path.point` | `path.point` | number | | gauge | 1 | | no |
| Autopilot | `path.points` | `path.points` | number | | gauge | 1 | | no |
| Autopilot | `battery.v` | | number | V | gauge | 1 | 10, 20, 50, 100 | yes |
| Autopilot | `battery.a` | | number | A | gauge | 1 | 10, 20, 50, 100 | yes |
| Autopilot | `battery.power` | | number | W | gauge | 1 | 10, 20, 50, 100 | yes |
| Autopilot | `battery.pct` | `battery.level` | number | % | gauge | 10 | | yes |
| Autopilot | `drive.left.speed`, `drive.right.speed` | | number | m/s | gauge | 1 | 10, 20, 50, 100 | yes |
| Autopilot | `drive.left.rpm`, `drive.right.rpm` | | number | rpm | gauge | 1 | 10, 20, 50, 100 | yes |
| Autopilot | `blade.on` | `blade.on` | bool | | gauge | 1 | | no |
| Autopilot | `blade.rpm` | | number | rpm | gauge | 1 | 10, 20, 50, 100 | yes |
| Autopilot | `system.psram.free` | | number | B | gauge | 10 | 10 | yes |
| Autopilot | `system.psram.pct` | | number | % | gauge | 10 | 10 | yes |
| Autopilot | `signal.rssi` | `signal.strength` | number | dBm | gauge | 60 | | yes |
| Autopilot | `direct.rssi` | | number | dBm | gauge | 10 | 1 | yes |
| Autopilot | `usage.total.up`, `usage.total.down` | | number | B | counter | 60 | 1, 2, 5, 10 | yes |
| Autopilot | `usage.ntrip.up`, `usage.ntrip.down` | | number | B | counter | 60 | 1, 2, 5, 10 | yes |
| Autopilot | `usage.mqtt.up.*`, `usage.mqtt.down.*` | | number | B | counter | 60 | 1, 2, 5, 10 | yes |
| Autopilot | `system.cpu`, `system.core0`, `system.core1` | | number | % | gauge | 10 | 1 | yes |
| Autopilot | `system.memory.free`, `system.memory.min_free`, `system.memory.largest` | | number | B | gauge | 10 | 10 | yes |
| Autopilot | `system.memory.pct` | | number | % | gauge | 10 | 10 | yes |
| Autopilot | `system.nvs.pct` | | number | % | gauge | 10 | | yes |
| Autopilot | `system.temperature` | | number | °C | gauge | 10 | 10 | yes |

- Processor load is read at most once per second on the autopilot: reading it briefly stops the task scheduler, which the board that drives the motors should not do often.
- `signal.rssi` offers no fast rates: the autopilot reads it once a minute. With CMUX on the modem link, the question uses its own channel, so the data connection does not have to pause. The draft [rmx-mower-autopilot PR 110](https://github.com/rmx-lt/rmx-mower-autopilot/pull/110) does it this way, and the connection stayed open on the real modem (2026-12-23).
- The first firmware offers no fast rates for `system.*` and `direct.rssi`, because it measures them only each 10 s.
- `direct.rssi` is the signal of the phone or laptop on the Wi-Fi of the mower, as the mower receives it. It is null while no device is on that Wi-Fi. When there is more than one, it is the one that uses the direct link.
- The autopilot has no disk. Their storage is flash: the settings area (`system.nvs.pct`) today, and one more metric per file system if a board gets one.

## 17. Direct link (Wi-Fi)

A phone or a laptop joins the mower's own Wi-Fi network, and the app at `https://app.rmx.lt` drives the mower over it. The commands and the data do not pass through the server. The autopilot runs the access point through the C6 on its board.

### 17.1 Network and address

| Item | Value |
|---|---|
| Network name | `mower-<name>` (§3), or `mower` while the board has no name |
| Security | WPA2 or WPA3 with a password. An open network is not allowed |
| Address of the mower | `192.168.4.1`. The mower gives the client its address (DHCP) |
| Link | WebSocket over TLS, `wss://<mower>.direct.rmx.lt/link`, port 443. `<mower>` is the name of the mower (§3), for example `mower-01` |

**The name.** The public DNS name `<mower>.direct.rmx.lt` points to `192.168.4.1`. Every mower has the same address, because each one has its own network. The server keeps the name and its public certificate ([Server-Infra](Server-Infra)). A page from an `https://` address can open only an encrypted link, so the certificate must be one that the browser trusts.

**The internet stays.** The address offer of the mower (DHCP) has no router. The phone then keeps its mobile internet while it is on the network of the mower, and loads the app from there.

**DNS on the mower.** The mower answers DNS questions on its address, for a laptop without internet. It answers its own name, which is the name in the stored certificate, with `192.168.4.1`. It refuses every other name (`REFUSED`), so that the client asks another server.

**One page.** On port 443, every address other than `/link` answers 404. On port 80 the mower serves one page without encryption, `http://192.168.4.1/`. It shows the one-time code for the certificates and can do nothing else (§18.5). There is no unencrypted link: the page cannot control the mower.

### 17.2 Access

- Each mower has its own Wi-Fi password of 12 to 63 characters, stored on the mower. It is never in a repository, a log or a message of this contract.
- A mower without a stored password does not start the access point. A mower without a stored certificate opens the access point but not the link. It gets its certificate with a one-time code (§18).
- The link has no login of its own: who knows the password can drive the mower and start the blade.
- A browser names the page that opens a WebSocket in the header `Origin`. The mower refuses the link with status 403 when `Origin` is present and is not `https://app.rmx.lt`. This keeps other web pages on the same phone away from the mower. A client without `Origin`, such as a script, is accepted.

### 17.3 Messages

One text frame holds one JSON object of at most 4096 bytes, with two fields:

```json
{ "type": "cmd", "data": { "id": "p-17", "cmd": "manual_start" } }
```

| `type` | Direction | `data` |
|---|---|---|
| `cmd` | client → mower | A command (§5) |
| `drive` | client → mower | A setpoint (§9) |
| `cmd/ack` | mower → client | An ack (§5) |
| `state` | mower → client | The state (§7.1) |
| `telemetry` | mower → client | Telemetry (§7.2) |
| `event` | mower → client | An event (§7.3) |
| `monitor` | mower → client | Samples of a stream that this client started (§15) |

The objects are the ones of those sections. §5.1 lists how the rules for time, setpoints and a lost connection differ. These points are special to the link:

- The mower sends its state right after the link opens, and again on each change.
- The mower sends telemetry **5 times per second** in every mode, also in `idle`. Each message holds at least `battery.v`, `battery.pct`, `drive.left.speed`, `drive.right.speed`, `blade.on` and `blade.rpm`.
- Events are sent while the link is open. An event from before is not sent later.
- A frame that is not an object of this form, or has an unknown `type`, is ignored.

The commands on the link are all commands of §8, except the ones that §5.1 names.

### 17.4 Who is in control

- The mower opens a new connection without a gap of 0.4 s in the setpoints of the one that is open.
- One client uses the link at a time. A new connection closes the older one, so a phone that lost its connection can come back at once. The closed client counts as lost (§17.5). Before the mower closes the older connection, it sends that client a WebSocket close frame with the code 4001 and the reason `replaced`. A client that gets this code does not connect again by itself, because two open screens would close each other for ever.
- The side whose command took the mower out of `idle` controls it until the mode is `idle` or `fault` again. The state field `control` says which side that is.
- `stop` works from both sides in every mode, whoever is in control. §5.1 says which other commands do not depend on who is in control.
- The other commands from the side that is not in control fail with `not_in_control`, and its setpoints are ignored.
- To take over, a side sends `stop` and then `manual_start`.

### 17.5 Link loss

- **Setpoints stop:** the rule of §9 applies unchanged. After 0.4 s without a valid setpoint, the motors and the blade stop and the event `drive_timeout` is sent. The mode stays `manual`.
- **Link is lost:** the WebSocket closes, or the mower receives nothing from the client for 5 s. The mower sends a WebSocket ping every second, and browsers answer it by themselves. When the link is lost while it controls the mower, the motors and the blade stop and the mode becomes `idle`.
- **Server link is lost (§4.2) while the direct link controls the mower:** nothing changes. The rules of §7.1 for a lost server link apply only while the server is in control.
- **Direct link is lost while the server controls the mower:** nothing changes.

### 17.6 Certificate of the link

The server renews the certificate of the direct link. While the certificate on the mower is still valid, the app brings the new one: it compares `cert_until` with the end date of the certificate on the server, and sends the one from the server when that one ends later.

The new certificate is one text in PEM format: the private key first, then the certificate of the mower, then the intermediate certificates. The text has at most 8192 bytes. It goes to the mower in parts, because a message holds at most 4096 bytes (§17.3):

```json
{ "id": "p-31", "cmd": "cert", "part": 1, "parts": 2, "data": "-----BEGIN PRIVATE KEY-----\n…" }
```

| Parameter | Rule |
|---|---|
| `part` | Number of this part, from 1 to `parts` |
| `parts` | Number of parts, from 1 to 8. The same in each part |
| `data` | The text of this part, 1 to 2048 characters of ASCII. The parts together, in order, are the PEM text |

- The client sends a part after the ack `done` of the part before. The result of a part that is not the last is `{"part": <number>}`.
- Part 1 starts again from the beginning. A part out of order fails with `bad_request`, and the mower drops the parts that it has. It also drops them when the link closes.
- After the last part the mower checks the text: it can read the key and the certificates, the key fits the certificate, and the certificate is for the name of the stored one. Only then it replaces the stored certificate. The result of the last part is `{"cert_until": <end date>}`, and the mower sends its state again.
- If a check fails, the command fails with `bad_cert`, and the stored certificate stays.
- The mower has no clock without the internet, so it does not compare dates. The client sends only a certificate that ends later than `cert_until`.
- The new certificate is used from the next connection. The open link stays open, and the mower does not restart.
- The private key is never in a log, an event, an ack or an error message. The client does not store it.

| `error` | When |
|---|---|
| `bad_cert` | The text is not a usable certificate and key for this mower. `message` says which check failed |

**First certificate.** A mower without a certificate, or with one that ended, cannot get one over this link, because a browser does not open it. It gets a new one with a one-time code (§18). The name in that certificate is then the name of the mower on the link.

## 18. Certificates by one-time code

A mower without valid certificates gets them from the server. The mower shows a one-time code on a small page on its Wi-Fi. A person who is logged in to the app enters the code and chooses the name of the mower. The mower asks the server until that is done, and then collects its certificates. The flow follows the device flow of [RFC 8628](https://www.rfc-editor.org/rfc/rfc8628). It needs LTE: the phone carries only the code, never a certificate.

| Certificate | Used for | Private key | Signed by |
|---|---|---|---|
| Login certificate | The MQTT connection to the server (§3). Its CN is the name of the mower | Made by the mower, ECDSA P-256. It never leaves the board | The server, with its own CA ([Device-CA](Device-CA)) |
| Link certificate | The direct link (§17), for the name `<name>.direct.rmx.lt` | Made by the server, and sent together with the certificate | The public authority of the server, because browsers must trust it |

How the app asks the server about a code and approves it is not part of this contract. It is in [Server-App](Server-App).

### 18.1 When the mower asks

- The mower needs certificates in three cases. It always gets both together.
  1. One of the two is missing.
  2. One of them ended by the clock of the mower.
  3. The broker refused the login certificate three times in a row, for example because it is revoked.
- A refusal is a TLS alert (the message that ends a TLS connection with a reason) from the broker, after the mower accepted the certificate of the broker. The reason in the alert does not matter: it is `certificate_revoked` for a revoked certificate, but another one when the server has a new signing key. A lost connection, a timeout and a wrong certificate of the broker are not refusals.
- A TCP reset during the login, after the mower accepted the certificate of the broker, also counts as a refusal. The broker closes the connection right after its alert, and the reset that follows can arrive before the mower reads the alert. Without this rule, a mower with a revoked certificate can stay locked out without notice.
- A lost line that ends with such a reset at that moment counts too. This does no harm: after three in a row the mower only becomes ready to ask for a code, and it keeps its certificates.
- In case 3 the mower keeps its certificates and still tries to connect. A login that works ends case 3. The direct link still works with the link certificate.
- When it needs certificates, a person asks for them by opening its page (§18.5). The mower then asks the server for a code. While the page stays open, a new code comes by itself after the old one ended.
- After the mower got a code, it asks for the certificates until that code ended, also when the page is closed: on a phone, the person leaves the page to open the app.
- Without an open page, the mower does not ask for a new code. The reason is mobile data: a link certificate that ended would otherwise cause requests every few seconds, day and night.
- The mower needs the internet and a set clock (§4.1) first, because it checks the certificate of the server.

### 18.2 Rules for both requests

- The address of the server is `https://app.rmx.lt`. The mower checks the certificate and the name of the server. It does not follow a redirect.
- Both requests are `POST` with a JSON object as the body and `Content-Type: application/json`. They need no login and carry no cookie.
- The mower sends the header `Origin` with the address of the server, `https://app.rmx.lt`. The server refuses every `POST` without it (status 403).
- Every answer of the two requests has `Cache-Control: no-store`. An answer has at most 16384 bytes.
- An error has the form `{"code": "…", "message": "…"}`. Programs read the status and `code`, and `message` is text for people.

| Status | `code` | When | What the mower does |
|---|---|---|---|
| 400 | `bad_request` | The body or the certificate request is not usable | Stops, shows `failed`. It asks again when a person opens the page again |
| 404 | `not_found` | Only §18.4: the code ended, or the server does not know it | Forgets the code. It asks for a new one if the page is open |
| 429 | `too_many_requests` | Too many requests. The header `Retry-After` has the seconds to wait | Waits for that time, then sends the same request again |
| other, or no answer within 15 s | | The server or the connection has a problem | Sends the same request again after 5 s. The wait doubles each time, up to 60 s |

Example of an error:

```json
{ "code": "not_found", "message": "this code is not valid any more" }
```

### 18.3 Ask for a code

`POST /api/mower-codes`

```json
{ "csr": "-----BEGIN CERTIFICATE REQUEST-----\n…\n-----END CERTIFICATE REQUEST-----\n" }
```

`csr` is a certificate request (PKCS#10) in PEM format, at most 2048 characters. Its key is ECDSA P-256, and it is signed with SHA-256 by that key. The signature proves that the mower has the private key. The server uses only the public key: it ignores the subject and every extension, because the person chooses the name.

Answer 200:

```json
{
  "device_code": "kP3vX0c9T1mQ7yLr5uZbN8wEoH2sJdGfA6iVtRnCx4M",
  "user_code": "WDJB-MJHT",
  "link": "https://app.rmx.lt/approve#WDJB-MJHT",
  "expires_in": 900,
  "interval": 5
}
```

| Field | Meaning |
|---|---|
| `device_code` | The secret of the mower for §18.4: 32 random bytes in base64url without padding, 43 characters. Who has it can collect a private key, so it is never on the page, in a log or in a message for people. The server stores only its hash |
| `user_code` | The one-time code for the person: 8 random letters from `BCDFGHJKLMNPQRSTVWXZ`, with a `-` in the middle. There are no vowels, so no words, and no digits that look like letters |
| `link` | The page of the app with the code in it. The code is behind the `#`, so the browser does not send it to a server and it is in no server log |
| `expires_in` | How long a person can approve the code, in seconds: 900 (15 minutes) |
| `interval` | The time between two requests of §18.4, in seconds |

- Each request gives a new code. The older codes of the same key end at once.
- If the answer is lost, the mower asks again and gets another code.
- The app accepts the code in upper or lower case, with or without the `-` and spaces.
- The code alone gives nothing: only a logged-in person can approve it. The link fills in the code and never approves by itself.
- The server slows down a person or an address that tries many codes.

### 18.4 Collect the certificates

`POST /api/mower-codes/collect`, every `interval` seconds:

```json
{ "device_code": "kP3vX0c9T1mQ7yLr5uZbN8wEoH2sJdGfA6iVtRnCx4M" }
```

Answer 202, nobody approved the code yet:

```json
{ "state": "waiting" }
```

Answer 200, the code is approved:

```json
{
  "name": "mower-01",
  "login_cert": "-----BEGIN CERTIFICATE-----\n…\n-----END CERTIFICATE-----\n-----BEGIN CERTIFICATE-----\n…\n-----END CERTIFICATE-----\n",
  "link_cert": "-----BEGIN PRIVATE KEY-----\n…\n-----END PRIVATE KEY-----\n-----BEGIN CERTIFICATE-----\n…\n-----END CERTIFICATE-----\n"
}
```

| Field | Meaning |
|---|---|
| `name` | The name of the mower that the person chose |
| `login_cert` | The login certificate, then the CA certificate of the server. PEM, at most 4096 bytes |
| `link_cert` | The text of §17.6: the private key, the link certificate, then the intermediate certificates. PEM, at most 8192 bytes |

- **The name** has 1 to 32 characters of `[a-z0-9-]` and does not begin or end with `-`. This is narrower than §3, because the name is also a DNS name. `app`, `events` and `status` are not allowed ([Device-CA](Device-CA)).
- **One use.** A code can be approved once. The approval works only when the server has both certificates. If it does not, the person sees why, and the code stays valid.
- **Lost answer.** After the approval, the same request gives the same certificates again for 15 minutes. After that the answer is 404. So the mower can ask again after a lost answer, and nobody has to approve twice.
- The mower asks until it gets 200, 400 or 404. It does not stop by itself when `expires_in` is over, because the approval can come in the last second.
- The mower keeps `device_code` only in memory. After a restart it needs a new code.

**Before it stores them**, the mower checks:

1. It can read `login_cert`, the certificate fits its own key, and the CN is `name`.
2. It can read `link_cert`, the key fits the certificate, and the certificate is for `<name>.direct.rmx.lt`.
3. Neither of the two certificates ended.

Only when all checks pass, the mower replaces both old certificates, together. If a check fails, it stores nothing, the old certificates stay, and the page shows `failed`.

**After it stored them**, the mower connects to the server with the login certificate, and the direct link uses the link certificate from the next connection. No restart is necessary. The name of the Wi-Fi network (§17.1) changes only at the next start, so the phone stays connected and can read the result.

The certificates stay after new firmware. No key is in a log, an event, a command or on the page.

### 18.5 The page of the mower

`http://192.168.4.1/` on the Wi-Fi of the mower, port 80. The network opens without a certificate, so that a person can reach this page.

| State | When | The page shows |
|---|---|---|
| `no internet` | The mower needs certificates, and it has no internet, no set clock or no answer from the server | That the mower waits for the internet |
| `waiting` | The mower has a code | If the server refused the login certificate, that is the first line. Then the code, `link` as a link, and how many minutes the code is still valid |
| `done` | Both certificates are stored and valid, and the broker does not refuse the login certificate (§18.1) | The name of the mower, and that the app can connect now |
| `failed` | The server refused the request, or a check of §18.4 failed | What failed, and that opening the page again starts a new try |

- The page loads itself again every 5 s while it is open. That is also how the mower knows that it is open: a load within the last 15 s. In the state `failed` the page stops loading itself, so the next load comes from a person and starts a new try.
- When the internet is lost while a code is valid, the page keeps the code and also says that there is no internet.
- The page can do nothing else. It has no field, no button and no command, and it shows no measurement, no key and no `device_code`. `GET /` is the only request on port 80. Every other address answers 404, and every other method 405.
- The page is not encrypted, because the browser has no certificate to trust yet. The Wi-Fi has a password, and the code alone gives nothing without a login in the app.
- The phone opens `link` over its mobile internet, which it keeps on this Wi-Fi (§17.1). A person with a laptop types the code into the app on another device.

## 19. Logs and crash reports

A developer reads the log of the mower and the report of a crash on the server, without USB. Both go only over MQTT to the server, not over the direct link.

A log line never holds a password, a key, a one-time code, a `device_code` (§18) or an identity of the modem or the SIM card. A crash report holds the stacks of the tasks, and a stack can hold a secret by chance. So the server gives crash reports only to a logged-in person, and they are never published.

### 19.1 Log lines

`mower/<name>/log`, QoS 1, not retained. One message holds a group of lines:

```json
{ "boot": 57, "index": 120, "lines": [
  { "uptime": 5210.482, "time": 1794650020.03, "level": "warning", "part": "link_server", "text": "no Wi-Fi network: no password is stored" },
  { "uptime": 5210.917, "time": 1794650020.46, "level": "error", "part": "motion", "text": "I2C failed, motors off" } ] }
```

| Field | Meaning |
|---|---|
| `boot` | The boot counter (§4.1) of the start in which the lines were made |
| `index` | The number of the first line in the message. The lines are numbered from 0 since the start, one after the other |
| `uptime` | Seconds since the start, when the line was made |
| `time` | The same moment as a time (§4.1), or null when the clock was not set then |
| `level` | `error`, `warning`, `info` or `debug` |
| `part` | The part of the firmware that wrote the line, at most 32 characters |
| `text` | The text, at most 200 bytes of UTF-8. A longer text is cut |

- **When.** The mower sends the lines that wait at most 2 s after the first of them was made, while the server link is up (§4.2).
- **Limits.** One message has at most 2048 bytes, so it holds up the LTE modem for about 0.2 s. The mower sends at most 16 KB of log messages per minute, about 2.5 % of what the modem can carry (§15). It waits for the broker's answer to one message before it sends the next.
- **Offline.** The mower keeps the newest 16 KB of lines in memory, about 180 lines. When that is full, the oldest line goes. The same buffer holds the lines that wait because of the limit per minute. After the link comes up, the mower sends the lines in order, a full buffer in about 2 minutes.
- **Lost lines.** Every line gets its number when it is made, also a line that is lost later. So a missing range is a gap that the server can show. Lost lines are not sent again. The lines of one message always follow each other without a gap.
- **Repeats.** The server ignores a line whose `boot` and number it already has.
- **Restart.** The buffer keeps its content over a restart and a crash, so the lines from before a crash arrive after it. After a loss of power they are lost: a write to the flash would stop the control of the motors for a moment.
- Logs never delay the control of the motors. When a line cannot be stored at once, it is lost and leaves a gap.

### 19.2 Log level

The command `log_level` (§8) sets which lines the mower keeps and sends: the lines of that level and of every more serious one. The normal level is `warning`: warnings and errors.

```json
{ "id": "c-77aa", "cmd": "log_level", "level": "info", "seconds": 600 }
```

| Parameter | Rule |
|---|---|
| `level` | `error`, `warning`, `info` or `debug` |
| `seconds` | Optional: how long the level holds, 1 to 3600, 600 unless given. After that the level is `warning` again. `warning` and `error` ignore it: `warning` is the normal level, and `error` holds until the next command or restart |

- The result is `{"level": "info", "seconds": 600}`: the level as it now is, and how long it holds, or null for `seconds` without an end.
- After a restart the level is `warning`. So a forgotten level never uses mobile data for long.
- A firmware that is built without the `debug` lines sends the lines that it has. The command is still `done`.

### 19.3 Crash report

When the firmware crashes, the board writes a crash report to its flash and restarts. The report is a core dump of ESP-IDF: the registers and the stack of each task. Its bytes are the whole image as ESP-IDF stores it, with its header and checksum (`esp_core_dump_image_get`). It holds only the stacks, not the other memory (`CONFIG_ESP_COREDUMP_CAPTURE_DRAM` is off). It has at most 256 KB, the size of its partition ([Mower-Autopilot](Mower-Autopilot)).

The mower holds one report. A newer crash replaces the older one, also if the server does not have it yet.

The server fetches the report in chunks, in the opposite direction of §12:

| Topic | Direction | QoS | Payload |
|---|---|---|---|
| `mower/<name>/crash/info` | up | 1 | JSON: the mower holds a report |
| `mower/<name>/crash/req` | down | 1 | JSON: the server asks for one chunk |
| `mower/<name>/crash/chunk` | up | 1 | Binary: the chunk |
| `mower/<name>/crash/res` | up | 1 | JSON: the request failed |
| `mower/<name>/crash/done` | down | 1 | JSON: the server has the whole report |

None of them is retained.

1. Each time the server link comes up (§4.2) and a report is stored, the mower publishes `crash/info`:

   ```json
   { "boot": 58, "sha256": "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08", "size": 22848,
     "elf_sha256": "14d02ee5a", "task": "link", "reason": "Store access fault" }
   ```

2. If the server already has a report with that `sha256` from this mower, it goes on with step 5.
3. The server asks for the chunks one after the other on `crash/req`:

   ```json
   { "request_id": "k0", "sha256": "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08", "chunk": 0 }
   ```

4. The mower answers each request with one chunk on `crash/chunk`, in the format of §12.2: 4096 bytes, only the last one is shorter. The SHA-256 in the header is the one of the whole report.
5. When the SHA-256 of the whole file is right and the report is stored safely, the server publishes `crash/done`:

   ```json
   { "sha256": "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08" }
   ```

6. The mower deletes the report with that `sha256`. It never deletes a report for another reason, except when a newer crash replaces it.

| Field of `crash/info` | Meaning |
|---|---|
| `boot` | The boot counter now. The crash was in an earlier start |
| `sha256` | SHA-256 of the whole report, 64 lower-case hex characters. It is also the name of the report |
| `size` | Size of the report in bytes |
| `elf_sha256` | The first 9 or more hex characters of the SHA-256 of the ELF file (the build result with the names of the functions) of the firmware that crashed. It finds the file that makes the report readable, also after an update |
| `task` | The task that crashed, or null |
| `reason` | What happened, as text for people, at most 200 characters, or null |

**Limits.** The server asks for at most one chunk per second, so a report uses at most about 4 KB/s and the largest one takes about a minute. It asks only while the state of the mower (§7.1) says `idle` or `fault`, so a report never slows down driving. The mower deletes a report only in these modes too, because that stops the processor for a moment. The server fetches at most 10 reports of one mower in 24 hours: a mower that crashes again and again does not use up the mobile data. After that it leaves the newest report on the mower until the next `crash/info` that it can take.

**Lost parts:**

- Without an answer within 10 s, the server asks for the same chunk again with a new `request_id`, up to 5 times in a row. Then it stops, keeps the chunks that it has, and goes on at the next `crash/info` with the same `sha256`.
- When the mower leaves `idle` and `fault`, the server waits. It goes on when the mower is back in one of them.
- A lost `crash/done` does no harm: the mower publishes `crash/info` again when the link comes up, and the server answers with `crash/done`.
- A request that the mower cannot answer gets an error on `crash/res`, in the format of §12.3. `not_found`: the mower has no report with that `sha256`, so the server drops the chunks that it has. `bad_request`: not a request, or a chunk number past the end. `internal`: the mower cannot read the report.
- If the SHA-256 of the whole file is wrong, the server drops the chunks and starts again, once for each `crash/info`.
- A stored report that is damaged is not offered: the mower deletes it and writes a log line with the level `error`.
