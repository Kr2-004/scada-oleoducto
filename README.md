# Pipeline SCADA Lab – Ignition 8.3

A small SCADA system for a simulated crude oil pipeline, built to practice the full workflow of a SCADA engineer: field communications, tag modeling, alarms, history, HMI, scripting and commissioning.

## The system

Two sites linked by a pipeline, each using a different protocol:

| Site | Signals | Protocol |
|---|---|---|
| **PS-01** Pump station | Suction tank level, suction and discharge pressure, outlet flow, two pumps (command, running, fault) | Modbus TCP (polling) |
| **TE-01** Delivery terminal | Arrival flow and pressure, totalizer, delivery tank level | MQTT (report by exception) |

A Python process model links both sites: flow depends on running pumps, discharge pressure on flow, the tank level on the balance between inflow and pumping, and a leak can be injected on demand.

```mermaid
flowchart LR
    PS01["PS-01<br/>Modbus TCP"] --> GW["Ignition Gateway 8.3"]
    TE01["TE-01<br/>MQTT"] --> BR["MQTT broker"] --> GW
    GW --> DB[("PostgreSQL<br/>history, alarms, events")]
    GW --> HMI["Perspective HMI"]
```

## Screenshots

**Overview.** PS-01 transmitters and pumps through reusable faceplates, TE-01 values received over MQTT.

![Overview](docs/images/overview.png)

**Alarm state.** Only the value in alarm turns red (LT-101 above its High-High setpoint after both pumps stopped).

![Alarm on LT-101](docs/images/alarm.png)

**Leak test.** Injected 25 m³/h leak: the imbalance steps to ~25 m³/h, the persistence counter climbs every 2 s and the leak flag sets after 5 cycles. The negative dip at pump start is the one-cycle skew between the MQTT and Modbus readings; it does not count toward the leak.

![Leak detection trend](docs/images/leak_trend.png)

**Alarm table.** Events from the fault tests: pump fault and mismatch, leak, high discharge pressure, communication loss.

![Alarm table](docs/images/alarm_table.png)

## What it covers

- **Communications:** Modbus TCP driver with manual addressing (32-bit floats, coils, discrete inputs) and MQTT Engine with reference tags.
- **Tags:** Transmitter and Pump UDTs with parameters, setpoint tags and expression members.
- **Alarms:** priorities, deadband, on-delays, Alarm Journal in SQL and a documented alarm philosophy (ISA-18.2).
- **History:** SQL historian on PostgreSQL with deadband compression, plus SQL queries for trends, aggregates, bad actors and data gaps.
- **HMI:** Perspective overview with reusable faceplates driven by a tag path parameter, alarm table and trends.
- **Scripting:** leak detection by flow balance (gateway timer + project library) and operator event logging through a Named Query.
- **Security:** Operator, Engineer and Viewer roles enforced both in the HMI and in tag write permissions, mandatory login, audit log and HTTPS.
- **Commissioning:** point-to-point check of every point and six fault tests (communication loss, MQTT loss, pump fault, leak, high pressure, low level).

## Repository

```
docs/        Design and commissioning documents
ignition/    Ignition project export
simulador/   Field simulator (PS-01 Modbus server, TE-01 MQTT publisher, process model)
sql/         Historian and alarm queries
tags/        Tag and UDT exports (JSON)
```

## Documents

| Document | Content |
|---|---|
| [Architecture](docs/01-architecture.md) | System diagram, components, data path, ports |
| [Naming convention](docs/02-naming-convention.md) | Tag hierarchy, ISA-5.1 IDs, UDT members, Modbus addresses, MQTT topics |
| [I/O list](docs/03-io-list.md) | All 20 points with address, range, history and alarms |
| [Alarm philosophy](docs/04-alarm-philosophy.md) | Priorities, standard settings and an alarm table with cause, consequence and operator action |
| [Security](docs/06-security.md) | Purdue model, IEC 62443 zones and conduits, implemented controls and gaps vs. production |
| [Improvement points](docs/05-improvements.md) | Findings from commissioning and what I would change for production |
| [Point-to-point and fault tests](docs/point_to_point.xlsx) | Commissioning record with results (Spanish) |

## Running it

**Requirements:** Ignition 8.3 (trial mode is enough), PostgreSQL, Python 3, an MQTT broker on port 1883 and the Cirrus Link MQTT Engine module.

1. Start the simulator. MQTT needs `paho-mqtt` 2.x; without it PS-01 still runs over Modbus.
   ```
   pip install paho-mqtt
   python simulador/simulador.py
   ```
2. In the Gateway, create a PostgreSQL connection named `scada_db` and a historian named `PipeCom_Historian`.
3. Add a Modbus TCP device named `PS01` pointing to `localhost:5020`.
4. Configure MQTT Engine to connect to the local broker.
5. Import `tags/udts.json` first, then `tags/tags.json`.
6. Import the project from `ignition/` and open the `Overview` view in Perspective.

## Results

All 12 points passed the point-to-point check and all applicable fault tests passed. Testing also surfaced real design issues (an auto-restarting pump after a fault, a low-level interlock that short-cycles the pumps, consequential alarms during a low-level event, leak detection that freezes on bad quality). They are documented in [Improvement points](docs/05-improvements.md).

## Scope

This is a learning lab, not a production design. Everything runs on one machine, DNP3 was left out, the HMI is intentionally basic and the fixes found during commissioning are documented rather than implemented.
