# Security

The lab runs on a single machine, so there is no real network segmentation. This document places each component in the Purdue model, lists the controls implemented in Ignition and describes what a production deployment would need.

## Purdue model

```mermaid
flowchart TB
    subgraph L45["Levels 4-5 · Enterprise"]
        ENT["Corporate network<br/>(not in the lab)"]
    end
    subgraph DMZ["Level 3.5 · OT DMZ"]
        REP["Historian replica<br/>Remote access jump host<br/>(not in the lab)"]
    end
    subgraph L3["Level 3 · Site operations"]
        DB[("PostgreSQL scada_db<br/>history, alarms, events, audit")]
    end
    subgraph L2["Level 2 · Supervisory control"]
        GW["Ignition Gateway 8.3<br/>Perspective HMI"]
        BR["MQTT broker"]
    end
    subgraph L1["Level 1 · Basic control"]
        PLC["PS-01 PLC<br/>Modbus TCP server"]
        RTU["TE-01 telemetry unit<br/>MQTT publisher"]
    end
    subgraph L0["Level 0 · Process"]
        PROC["Pumps, tanks, transmitters<br/>(process model in simulador.py)"]
    end

    ENT -. "HTTPS, read only" .- REP
    REP -. "replication, outbound from OT" .- DB
    DB --- GW
    GW --- PLC
    BR --- GW
    RTU --- BR
    PLC --- PROC
    RTU --- PROC
```

In a real installation there would be a firewall at every level boundary, and data would only flow out of OT toward the DMZ, never directly in from the enterprise network.

## Zones and conduits (IEC 62443)

| Zone | Levels | Components |
|---|---|---|
| Field | 0–1 | PS-01 PLC, TE-01 telemetry unit |
| Supervisory | 2 | Ignition Gateway, MQTT broker, operator stations |
| Operations | 3 | PostgreSQL |
| DMZ | 3.5 | Historian replica, jump host |
| Enterprise | 4–5 | Business users |

| Conduit | Protocol | Lab | Production |
|---|---|---|---|
| Field ↔ Supervisory | Modbus TCP | Port 5020, no authentication | Firewall allowing only the Gateway IP to port 502; Modbus/TCP Security or a protocol-aware firewall |
| Field ↔ Supervisory | MQTT | Port 1883, username/password, plain text | Port 8883 with TLS and client certificates |
| Supervisory ↔ Operations | JDBC | Port 5432, local | Dedicated DB account with minimum privileges, TLS |
| Supervisory ↔ Users | HTTPS | Port 8043, self-signed certificate | Certificate from the company CA |
| Operations ↔ DMZ | Historian replication | – | One-way, outbound only |

## Implemented controls

**Users and roles.** Three roles in the Gateway user source, mapped to Perspective security levels under `Authenticated/Roles`:

| Role | Test user | Start/Stop pumps | Change alarm setpoints |
|---|---|---|---|
| Viewer | view1 | No (buttons disabled) | No |
| Operator | op1 | Yes | No |
| Engineer | eng1 | Yes | Yes |

**Protection at two layers.**

- HMI: Start/Stop buttons are enabled with `isAuthorized()` for Operator and Engineer.
- Tags: write permissions on the UDT members. `Cmd` accepts writes only from Operator and Engineer; `SP_*` only from Engineer. A write from a script or another client is rejected too, not just hidden in the screen.

**Session login.** The Perspective project requires `Authenticated` to open a session.

**HTTPS.** Self-signed certificate installed and Force Secure Redirect enabled; the Gateway and sessions are served on port 8043.

**Audit log.** A database audit profile on `scada_db` records user actions from the project (for example starting a pump) in the `audit_events` table, with user, action, target and timestamp.

**MQTT broker.** Default password changed.

All three roles were tested with one incognito window per user, with the results in the table above.

## Gaps vs. production

| Gap | Risk | What a real system would have |
|---|---|---|
| Everything on one machine | A single compromise reaches every level | Separate hosts per zone, firewalls between levels |
| Modbus TCP without authentication | Anyone on the network can read or write coils and registers, including starting pumps | Network segmentation, firewall whitelisting, read-only access where possible |
| MQTT without TLS | Credentials and values travel in plain text | TLS on 8883, client certificates, topic ACLs |
| MQTT credentials hardcoded in `simulador.py` and committed to the repository | Credentials exposed to anyone with repository access | Read them from environment variables or a `.env` file (already in `.gitignore`) |
| Self-signed certificate | Users get used to accepting certificate warnings | Certificate from the company CA |
| Local user source | No central account management | Active Directory / LDAP with individual accounts |
| No remote access design | – | VPN to a jump host in the DMZ, MFA, session recording |
| No backup and patching procedure | Unrecoverable after a failure or attack | Tested Gateway backups (`.gwbk`, kept out of the repository), planned patch windows |

## Modbus without authentication: risk and mitigation

Modbus TCP has no authentication, authorization or encryption. Any device that can reach port 502 can send a "write single coil" and start or stop a pump, or write a holding register and change a value. In this lab the coils `C1` and `C2` command the pumps, and `C10` and `C11` inject faults: a write from any machine on the network would be accepted without question. The SCADA tag permissions do not help here, because an attacker would talk to the PLC directly, not through Ignition.

Mitigation in layers:

1. **Segmentation.** PLCs on an isolated field network. Only the SCADA server can reach them, enforced by a firewall rule that allows only its IP and port 502.
2. **Least function.** Disable write function codes from any source other than SCADA, using a protocol-aware firewall or the PLC's own access list.
3. **Detection.** Passive OT network monitoring to alert on Modbus writes from unknown sources or unusual function codes.
4. **Protocol.** Modbus/TCP Security (TLS) or OPC UA with certificates where devices support it.

Real-world reference: the Colonial Pipeline incident (2021) started in the IT network, yet the pipeline was shut down as a precaution. It shows why separating IT from OT and having clear boundaries matters even when the control system itself is not compromised.
