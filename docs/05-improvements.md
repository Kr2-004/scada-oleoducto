# Improvement points

Findings from the point-to-point and fault tests (Nov 27 and 29, 2026). The lab works as intended; this is what I would change before taking it to a real system.

## Process control and safety

- **Pump fault latch.** When the fault clears, the pump restarts on its own because the run command is still active. It should stay stopped until an operator reset. In the field this belongs in the PLC; SCADA only shows the state and sends the reset.
- **Low-level interlock without hysteresis.** With LT-101 near 5 % the pumps start and stop every few seconds. It needs a band (for example stop at 5 % and allow start above 15 %) or a latch.

## Alarms

- **Consequential alarms.** A low level raises 4 alarms in under 40 s: LT-101 L/LL and PT-101 L/LL. Suction pressure depends on level, so PT-101 L/LL add no new information. Suppress them by state or remove them (ISA-18.2).
- **Masked mismatch.** During the pump start/stop cycling, Mismatch never lasts the 10 s on-delay and the alarm never shows.
- **No high-level alarm on LT_201.** The delivery tank reaches 100 % without warning.
- **No MQTT loss alarm for TE-01.** The simulator publishes an OFFLINE state (Last Will) but nothing watches it.
- **Sample_Tags enabled.** "Ramp High Alarm" comes from Ignition's sample tag provider and shows up every few minutes. Disable the provider.
- **Alarm table without Clear Time.** It only shows activation time; add the column to measure return-to-normal times.

## Leak detection (line_balance script)

- If FT-101 or FT_201 lose quality, the script returns without writing and Imbalance/Leak keep their last value as if valid. Add a "detection available" tag with its own alarm.
- Line/Count grows without limit while the leak lasts. Cap it at the persistence value.
- No hysteresis on clear: with an imbalance near 15 m³/h the alarm can chatter.
- Fixed 15 m³/h threshold: 8 % of flow with one pump and 4 % with two. Consider a threshold relative to flow.
- During transients FT_201 (MQTT) and FT-101 (Modbus) are sampled one cycle apart and the apparent imbalance reaches ~40 m³/h. The 5-cycle persistence covers it today.

## HMI

- **Basic design.** The HMI is intentionally simple because the goal of the lab was to test communications, tags, alarms and history. For a real environment it would need a full redesign following ISA-101: display hierarchy (overview, station, detail), grayscale palette with color only for alarms and abnormal states, embedded trends next to each variable, navigation between stations, process graphics (simplified pipeline P&ID) and faceplates with setpoints, modes and confirmed commands.
- **FT-101 shows -0.0 at rest.** Add a low-flow cutoff.
- **TE-01 does not use a faceplate.** Its labels are standalone because the tags are not UDT instances. Create a UDT for MQTT tags and reuse the Transmitter faceplate.
- **Pump faceplate only indicates Fault.** Include Mismatch in the alarm color too.

## Simulator

- P-102 fault cannot be tested: the simulator always writes DI4 = 0.
