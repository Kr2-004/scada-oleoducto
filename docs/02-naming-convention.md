# Naming convention

## Tag hierarchy

```
Pipeline / <Site> / <Equipment> / <Signal>
```

| Level | Values | Example |
|---|---|---|
| Site | `PS-01` pump station · `TE-01` delivery terminal · `Line` line-wide calculations | `Pipeline/PS-01` |
| Equipment | Instrument or equipment ID | `Pipeline/PS-01/LT-101` |
| Signal | UDT member | `Pipeline/PS-01/LT-101/PV` |

## Instrument IDs

Based on ISA-5.1: function letters + loop number.

| Letters | Meaning |
|---|---|
| LT | Level transmitter |
| PT | Pressure transmitter |
| FT | Flow transmitter |
| FQ | Flow totalizer |
| P | Pump |

The number identifies the site: **1xx** for PS-01 and **2xx** for TE-01. Within a site, loops are numbered in the flow direction (PT-101 suction, PT-102 discharge).

PS-01 uses a hyphen (`LT-101`) and TE-01 an underscore (`LT_201`), because TE-01 names come from the JSON fields published over MQTT. A production system would unify them with a UDT for MQTT tags.

## UDT members

| UDT | Member | Description |
|---|---|---|
| Transmitter | `PV` | Process value |
| | `SP_HH`, `SP_H`, `SP_L`, `SP_LL` | Alarm setpoints (memory tags) |
| Pump | `Cmd` | Run command (write) |
| | `Run` | Running feedback |
| | `Fault` | Fault |
| | `Mismatch` | Command and feedback disagree (expression) |
| | `RunHours` | Running hours |

UDT parameters in PascalCase: `Device`, `Address`, `MaxRange`, `Unit`, `TagGroup`, `CmdCoil`, `RunDI`, `FaultDI`.

## Modbus addresses (Ignition driver)

| Prefix | Table | Example |
|---|---|---|
| `HRF` | Holding register, 32-bit float | `[PS01]HRF1` = registers 40001-40002 |
| `C` | Coil | `[PS01]C1` = coil 00001 |
| `DI` | Discrete input | `[PS01]DI1` = input 10001 |

Driver addresses are 1-based; the simulator uses 0-based offsets (offset = address − 1).

## MQTT topics

| Topic | Content |
|---|---|
| `oleoducto/<Site>` | JSON with the site signals |
| `oleoducto/<Site>/estado` | `ONLINE` / `OFFLINE`, retained (Last Will) |

## Alarms

Fixed names: `High-High`, `High`, `Low`, `Low-Low` for analog alarms; `Fault`, `Mismatch` for pumps; `Comm Loss`, `Possible Leak` for site and line conditions.

## Other

| Item | Convention | Example |
|---|---|---|
| Test tags | `Testing Tags/<Protocol>/Test_<Signal>` | `Testing Tags/Modbus/Test_LT01` |
| Views | `Faceplates/<UDT>` for reusable views | `Faceplates/Transmitter` |
| Script library | snake_case | `line_balance` |
| Gateway timers | PascalCase | `LineBalance` |
| SQL tables | snake_case | `operation_events` |
| Named Queries | verb_object | `log_event` |
