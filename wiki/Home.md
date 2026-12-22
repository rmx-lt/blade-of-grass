# Blade of Grass

An open source **robotic lawn mower** project: the mower, a cloud server it talks to, and a client app to watch and control it.

This wiki holds the project's knowledge. Work is planned in issues on the **[Blade of Grass project](https://github.com/orgs/rmx-lt/projects/1)**; the code lives in the [rmx-lt](https://github.com/rmx-lt) repos.

## Components

| Part | Repo | What it is | Wiki |
|---|---|---|---|
| **rmx-server** | [rmx-server-infra](https://github.com/rmx-lt/rmx-server-infra) | Server infrastructure: hardened Ubuntu VPS, Docker Compose, Caddy (HTTPS, secure WebSockets), Mosquitto (MQTT over TLS) | [Server-Infra](Server-Infra) · [Server-Infra-Ansible](Server-Infra-Ansible) |
| | [rmx-server-app](https://github.com/rmx-lt/rmx-server-app) | Go backend (MQTT ingest, TimescaleDB storage, REST/WebSocket API) and React/TypeScript frontend to monitor and control the mower; today a working rehearsal of the production stack | [Server-App](Server-App) |
| **rmx-mower** | [rmx-mower-autopilot](https://github.com/rmx-lt/rmx-mower-autopilot) | Mower firmware on the ESP32-P4 board: sensors, motion and blade control, safety, and all communications (LTE through the modem bridge, MQTT over TLS, NTRIP, OTA) | [Mower-Autopilot](Mower-Autopilot) · [Mower-Hardware](Mower-Hardware) |
| | [rmx-mower-gateway](https://github.com/rmx-lt/rmx-mower-gateway) | Modem bridge firmware on the modem board (ESP32 + SIM7600G-H): it passes the modem to the P4, which runs LTE, MQTT over TLS and the rest of the communications | [Mower-Gateway](Mower-Gateway) · [Mower-Gateway-Knowledge](Mower-Gateway-Knowledge) · [Mower-Hardware](Mower-Hardware) |

What is done, next and planned: the [project board](https://github.com/orgs/rmx-lt/projects/1).

## Architecture

```mermaid
flowchart LR
    app["Web App"]
    mower["Mower"]

    subgraph deployment[" "]
        web["Web Server"]
        broker["MQTT Broker"]
        server["Server"]
        db[("Database")]
    end

    app -- "HTTPS" --- web
    mower -- "MQTT" --- broker
    web --- server
    broker --- server
    server --- db
```

The frame is the deployment on the VPS. Each component in it is one Docker container. The names follow the [Business Central topology](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/deployment/product-and-architecture-overview), which has no MQTT broker.

| Component | What it is | Container | Role |
|---|---|---|---|
| **Web App** | rmx-server-app frontend | none, runs in the browser | Shows the mower and controls it |
| **Mower** | rmx-mower | none, runs on the mower's boards | Mows, and keeps itself safe |
| **Web Server** | Caddy | `caddy` | Receives HTTPS and secure WebSockets, and passes them to the Server |
| **MQTT Broker** | Mosquitto | `mosquitto` | Passes MQTT messages between the mowers and the Server |
| **Server** | rmx-server-app backend (Go) | `app` | The central hub: logins, maps, commands and telemetry. It also sends the Web App's files to the browser |
| **Database** | TimescaleDB | `db` | Holds the data |

- **Mower ↔ MQTT Broker:** MQTT over TLS. Each mower has its own login and may only use its own topics (`mower/<id>/…`): telemetry, online status (last will), commands and command acknowledgements. The contract is [Mower-Protocol](Mower-Protocol).
- **Web App ↔ Web Server:** HTTPS for the REST API and the Web App itself, plus secure WebSockets for live updates. Browsers never talk to the MQTT broker directly.
- **GPS corrections:** the mower gets them directly from the NTRIP caster, not through the Server, so positioning keeps working while the Server is down ([Mower-Protocol §13](Mower-Protocol#13-corrections-ntrip)).
- **Inside the deployment:** every component runs in Docker. The Database sits on an internal network that only the Server can reach.
- **Safety lives on the mower.** It stops by itself if the connection or command acknowledgements are lost, and never relies on the server to stop the blades.
- **Device CA:** the server signs a client certificate for each mower. The root key stays on the owner's PC ([Device-CA](Device-CA)). The mower logs in with its certificate. The app and PC tools use password logins.

## Public endpoints

| Endpoint | Protocol | Purpose |
|---|---|---|
| `https://rmx.lt` | HTTPS | Website |
| `https://app.rmx.lt` | HTTPS, WSS | rmx-server: client app, its API and live updates |
| `mqtt.rmx.lt:8884` | MQTT over TLS | Mowers, login with the device certificate |
| `mqtt.rmx.lt:8883` | MQTT over TLS | PC tools, login with a password |

## Local layout

The component repos are cloned inside the blade-of-grass repo folder (its `.gitignore` excludes them):

```
blade-of-grass/            ← meta repo
├── rmx-server/
│   ├── rmx-server-infra/
│   └── rmx-server-app/
└── rmx-mower/
    ├── rmx-mower-gateway/
    └── rmx-mower-autopilot/
```

## Editing this wiki

Pages live in each repo's `wiki/` folder and change by pull request. The rules are in [Wiki-Policy](Wiki-Policy).

## Repo settings

What runs in GitHub Actions, when and why: [Pipelines](Pipelines).

Branch rulesets and `has_wiki` of every rmx-lt repo come from `tools/rulesets/` in blade-of-grass. Change the definitions there, run `python tools/rulesets/apply.py` (dry run), then `python tools/rulesets/apply.py --apply`. They are applied per repo because organization rulesets need GitHub Team.

A weekly workflow runs `python tools/drift/scan.py`. It opens one issue when a caller workflow, a ruleset, `has_wiki`, `LICENSE` or `README.md` drifts, or when the GitHub wiki has commits after the last publish. The workflow uses the org secret `DRIFT_SCAN_TOKEN` (Administration read, Contents read, Issues write on the rmx-lt repos).

## License

Code and documentation are licensed under [Apache-2.0](https://github.com/rmx-lt/blade-of-grass/blob/development/LICENSE).
