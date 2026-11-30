# I/O list

Base tag path: `[default]Pipeline/`. AI = analog input, DI = discrete input, DO = discrete output, Calc = calculated in Ignition.

## PS-01 – Pump station (Modbus TCP, device PS01)

| Tag | Description | Type | Address | Data type | Range | Unit | Tag group | History | Alarms |
|---|---|---|---|---|---|---|---|---|---|
| PS-01/LT-101/PV | Suction tank level | AI | HRF1 (40001-02) | Float4 | 0–100 | % | Slow | Yes | LL 10 · L 20 · H 90 · HH 95 |
| PS-01/PT-101/PV | Suction pressure | AI | HRF3 (40003-04) | Float4 | 0–500 | kPa | Fast | Yes | LL 40 · L 60 · H 450 · HH 480 |
| PS-01/PT-102/PV | Discharge pressure | AI | HRF5 (40005-06) | Float4 | 0–4000 | kPa | Fast | Yes | H 3400 · HH 3800 |
| PS-01/FT-101/PV | Outlet flow | AI | HRF7 (40007-08) | Float4 | 0–400 | m³/h | Fast | Yes | H 380 · HH 390 |
| PS-01/P-101/Cmd | P-101 run command | DO | C1 (00001) | Boolean | 0/1 | – | Default | No | – |
| PS-01/P-101/Run | P-101 running | DI | DI1 (10001) | Boolean | 0/1 | – | Default | Yes | – |
| PS-01/P-101/Fault | P-101 fault | DI | DI2 (10002) | Boolean | 0/1 | – | Default | Yes | Fault |
| PS-01/P-101/Mismatch | Command ≠ running | Calc | `Cmd != Run` | Boolean | 0/1 | – | – | No | Mismatch (10 s) |
| PS-01/P-102/Cmd | P-102 run command | DO | C2 (00002) | Boolean | 0/1 | – | Default | No | – |
| PS-01/P-102/Run | P-102 running | DI | DI3 (10003) | Boolean | 0/1 | – | Default | Yes | – |
| PS-01/P-102/Fault | P-102 fault | DI | DI4 (10004) | Boolean | 0/1 | – | Default | Yes | Fault |
| PS-01/P-102/Mismatch | Command ≠ running | Calc | `Cmd != Run` | Boolean | 0/1 | – | – | No | Mismatch (10 s) |
| PS-01/Comm_OK | PS-01 communication | Calc | `isGood(LT-101/PV)` | Boolean | 0/1 | – | – | No | Comm Loss (60 s) |

Each transmitter's setpoints (`SP_HH`, `SP_H`, `SP_L`, `SP_LL`) are memory tags inside the UDT. L/LL alarms on PT-102 and FT-101 do not apply and are disabled with a −1 setpoint.

## TE-01 – Delivery terminal (MQTT, topic `oleoducto/TE-01`)

| Tag | Description | Type | JSON field | Data type | Range | Unit | History | Alarms |
|---|---|---|---|---|---|---|---|---|
| TE-01/FT_201 | Arrival flow | AI | FT_201 | Float4 | 0–400 | m³/h | Yes | – |
| TE-01/PT_201 | Arrival pressure | AI | PT_201 | Float4 | 0–1000 | kPa | Yes | – |
| TE-01/FQ_201 | Delivered volume (totalizer) | AI | FQ_201 | Float4 | – | m³ | Yes | – |
| TE-01/LT_201 | Delivery tank level | AI | LT_201 | Float4 | 0–100 | % | Yes | – |

These are reference tags pointing to `[MQTT Engine]oleoducto/TE-01/<field>`.

## Line – Line calculations (LineBalance script)

| Tag | Description | Type | Source | Data type | Unit | History | Alarms |
|---|---|---|---|---|---|---|---|
| Line/Imbalance | FT-101 − FT_201 | Calc | Script, every 2 s | Float4 | m³/h | Yes | – |
| Line/Count | Consecutive cycles above threshold | Calc | Script | Int4 | – | Yes | – |
| Line/Leak | Probable leak | Calc | Script: 5 cycles with imbalance > 15 m³/h | Boolean | – | Yes | Possible Leak |

## Simulation signals

Exist only in the simulator to inject faults during testing; not part of the system.

| Tag | Address | Function |
|---|---|---|
| Testing Tags/Test_Leak | C10 | Injects a 25 m³/h leak |
| Testing Tags/Modbus/Test_P101_Fault | C11 | Injects a P-101 fault |

## Summary

| Type | Count |
|---|---|
| AI Modbus | 4 |
| AI MQTT | 4 |
| DI | 4 |
| DO | 2 |
| Calculated | 6 |
| **Total** | **20** |
