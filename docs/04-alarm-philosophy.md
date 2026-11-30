# Alarm philosophy

Based on ISA-18.2. Applies to all alarms in the `[default]` provider.

## Principles

1. An alarm exists only if the operator has to do something. If there is no action, it is an event or a status, not an alarm.
2. Every alarm has a documented cause, consequence and expected action (table below).
3. Priority depends on the consequence of not acting and the time available to act.
4. One root cause should not raise several alarms. Consequential alarms are suppressed or removed.

## Priorities

| Priority | Consequence if no action is taken | Response time |
|---|---|---|
| Critical | Risk to people, environment or pipeline integrity | Immediate |
| High | Equipment damage or loss of operation | Under 5 min |
| Medium | Abnormal operation, no immediate damage | Under 15 min |
| Low | Needs attention within the shift | Shift |

Reference distribution: about 5 % Critical, 15 % High and 80 % Medium and Low.

## Standard configuration

| Type | Deadband | On-delay | Setpoint |
|---|---|---|---|
| Analog (Transmitter UDT) | 1 % of range | 5 s | UDT `SP_*` tags |
| Pump mismatch | – | 10 s | – |
| Communication loss | – | 60 s | – |
| Leak | – | 10 s (5 cycles of 2 s in the script) | Imbalance > 15 m³/h |

Setpoints can only be changed by the engineering role. All alarms are logged to the Alarm Journal (`alarm_events` in `scada_db`).

## Alarm table

| Tag | Alarm | Setpoint | Priority | Likely cause | Consequence | Operator action |
|---|---|---|---|---|---|---|
| LT-101 | High-High | 95 % | Critical | Inflow higher than pumping | Suction tank overflow | Start the second pump; coordinate with upstream to reduce inflow |
| LT-101 | High | 90 % | High | Pumps stopped or not enough pumping | Approaching overflow | Start a pump or increase pumping |
| LT-101 | Low | 20 % | Medium | Pumping higher than inflow | Approaching low-level trip | Stop one pump |
| LT-101 | Low-Low | 10 % | High | Sustained pumping with no inflow | Cavitation; pumps trip at 5 % | Stop the pumps |
| PT-101 | High-High | 480 kPa | Critical | Instrument failure or suction overpressure | Suction damage | Check instrument and level; stop pumps if confirmed |
| PT-101 | High | 450 kPa | High | Same as High-High | Same as High-High | Check instrument and level |
| PT-101 | Low | 60 kPa | Medium | Low tank level | Cavitation | See LT-101 (consequential) |
| PT-101 | Low-Low | 40 kPa | High | Low tank level | Cavitation | See LT-101 (consequential) |
| PT-102 | High-High | 3800 kPa | Critical | Closed valve downstream or blockage | Line overpressure | Stop the pumps |
| PT-102 | High | 3400 kPa | High | Two pumps at high level, downstream restriction | Approaching maximum pressure | Stop one pump; check downstream valves |
| FT-101 | High-High | 390 m³/h | Critical | Flow above design or downstream rupture | Overspeed, possible leak | Stop one pump; compare with FT_201 |
| FT-101 | High | 380 m³/h | High | Flow near maximum | Off-design operation | Reduce pumping |
| P-101 / P-102 | Fault | Fault = 1 | Medium | Electrical or mechanical failure | Loss of pumping | Check in the field; start the standby pump |
| P-101 / P-102 | Mismatch | Cmd ≠ Run, 10 s | Medium | Pump did not respond to command | Unexpected state | Check permissives and field |
| PS-01 | Comm Loss | Comm_OK = 0, 60 s | Critical | Link or field device down | No visibility or control of the station | Notify field crew; do not operate PS-01 blind |
| Line | Possible Leak | Leak = 1 | Critical | Leak or measurement error | Spill | Check FT-101 and FT_201 quality; stop pumping per procedure and notify |

## Current state vs. philosophy

- Priority is fixed in the UDT (HH Critical, H High, L Medium, LL High), so it is the same for every transmitter. This leaves 6 of 18 alarms as Critical (33 %), far above the 5 % reference. Rationalization would assign priority per instance.
- PT-101 Low and Low-Low are consequential to LT-101 Low and Low-Low. Candidates for state-based suppression.
- Alarms that do not apply are disabled with a −1 setpoint; disabling the alarm itself would be clearer.
- No shelving or suppression is implemented.
- The HMI uses a single alarm style; per ISA-101 each priority should have its own color.

## KPIs to monitor

Using the queries in `sql/queries.sql` against the Alarm Journal:

| KPI | Reference |
|---|---|
| Alarms per operator per hour | Acceptable ~6, maximum manageable ~12 |
| Alarm flood | More than 10 alarms in 10 minutes |
| Most frequent alarms (bad actors) | Review the top 10 weekly |
| Alarms active for more than 24 h | None without justification |
