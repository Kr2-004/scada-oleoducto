# Architecture

SCADA lab for a two-site crude oil pipeline: a pump station (PS-01) and a delivery terminal (TE-01). Field devices are simulated in Python; everything else runs on Ignition 8.3 on a single machine.

## Diagram

```mermaid
flowchart LR
    subgraph FIELD["Simulated field - simulador.py"]
        PS01["PS-01 Pump station<br/>Modbus TCP server :5020"]
        TE01["TE-01 Delivery terminal<br/>MQTT publisher"]
    end

    BROKER["MQTT broker<br/>localhost:1883"]

    subgraph GW["Ignition Gateway 8.3"]
        MB["Modbus TCP driver<br/>device PS01"]
        ME["MQTT Engine"]
        TAGS["Tag provider<br/>UDTs, alarms, scripts"]
        HIS["Historian<br/>PipeCom_Historian"]
        AJ["Alarm Journal"]
        PER["Perspective<br/>PipeCom project"]
    end

    DB[("PostgreSQL<br/>scada_db")]
    OP["Operator<br/>web browser"]

    PS01 -- "Modbus TCP, polling" --> MB
    TE01 -- "JSON, QoS 1" --> BROKER
    BROKER -- "subscription" --> ME
    MB --> TAGS
    ME --> TAGS
    TAGS --> HIS --> DB
    TAGS --> AJ --> DB
    TAGS --> PER --> OP
```

## Components

| Component | Role | Details |
|---|---|---|
| PS-01 (simulator) | Acts as the pump station PLC | Modbus TCP server on port 5020. 32-bit floats, ABCD byte order |
| TE-01 (simulator) | Acts as the terminal telemetry unit | Publishes `oleoducto/TE-01` as JSON every second. Last Will on `oleoducto/TE-01/estado` (ONLINE / OFFLINE, retained) |
| Process model | Links both sites | Flow from running pumps, suction tank level, pressures, injectable leak. Time accelerated x300 |
| MQTT broker | Between TE-01 and the Gateway | Local, port 1883, username and password |
| Modbus TCP driver | Ignition Modbus client | Device `PS01`, addresses entered manually (HRF, C, DI) |
| MQTT Engine | Ignition MQTT client (Cirrus Link) | Creates the `[MQTT Engine]` provider; TE-01 tags in `[default]` are reference tags |
| `[default]` provider | Data model | Transmitter and Pump UDTs, alarms, calculated tags |
| LineBalance script | Leak detection by flow balance | Gateway timer every 2 s, `line_balance` project library |
| Historian | Process history | `PipeCom_Historian` provider on PostgreSQL, on change with deadband |
| Alarm Journal | Alarm event log | `alarm_events` table in `scada_db` |
| `log_event` Named Query | Operator action log | Inserts into `operation_events` (site, equipment, event, user) |
| Perspective | HMI | Overview, Alarms and Trends views, UDT-based faceplates |

## Data path

1. The model computes the tank level and writes it to registers 40001-40002 on PS-01.
2. The Modbus driver polls it at the tag's tag group rate (Slow for level, Fast for pressure and flow).
3. The value reaches `Pipeline/PS-01/LT-101/PV` with quality and timestamp.
4. UDT alarms are evaluated against the `SP_*` setpoint tags.
5. If it changed by more than the deadband, it is stored in the historian.
6. Perspective shows it in the Transmitter faceplate.

TE-01 follows the same path, except the value arrives published over MQTT (report by exception) instead of being polled.

## Ports

| Service | Port |
|---|---|
| Modbus TCP (PS-01) | 5020 |
| MQTT | 1883 |
| Ignition Gateway | 8088 |
| PostgreSQL | 5432 |
