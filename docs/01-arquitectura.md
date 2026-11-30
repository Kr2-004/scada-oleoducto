# Arquitectura

Laboratorio de un SCADA para un oleoducto de dos sitios: una estación de bombeo (PS-01) y una terminal de entrega (TE-01). Los equipos de campo están simulados en Python; todo lo demás corre en Ignition 8.3 sobre una sola máquina.

## Diagrama

```mermaid
flowchart LR
    subgraph CAMPO["Campo simulado - simulador.py"]
        PS01["PS-01 Estación de bombeo<br/>Servidor Modbus TCP :5020"]
        TE01["TE-01 Terminal de entrega<br/>Publicador MQTT"]
    end

    BROKER["Broker MQTT<br/>localhost:1883"]

    subgraph GW["Ignition Gateway 8.3"]
        MB["Driver Modbus TCP<br/>dispositivo PS01"]
        ME["MQTT Engine"]
        TAGS["Proveedor de tags<br/>UDTs, alarmas, scripts"]
        HIS["Historian<br/>PipeCom_Historian"]
        AJ["Alarm Journal"]
        PER["Perspective<br/>proyecto PipeCom"]
    end

    DB[("PostgreSQL<br/>scada_db")]
    OP["Operador<br/>navegador web"]

    PS01 -- "Modbus TCP, polling" --> MB
    TE01 -- "JSON, QoS 1" --> BROKER
    BROKER -- "suscripción" --> ME
    MB --> TAGS
    ME --> TAGS
    TAGS --> HIS --> DB
    TAGS --> AJ --> DB
    TAGS --> PER --> OP
```

## Componentes

| Componente | Función | Detalle |
|---|---|---|
| PS-01 (simulador) | Hace de PLC de la estación de bombeo | Servidor Modbus TCP en el puerto 5020. Floats de 32 bits en orden ABCD |
| TE-01 (simulador) | Hace de equipo de telemetría de la terminal | Publica `oleoducto/TE-01` en JSON cada segundo. Last Will en `oleoducto/TE-01/estado` (ONLINE / OFFLINE, retenido) |
| Modelo de proceso | Une los dos sitios | Caudal según bombas en marcha, nivel del tanque de succión, presiones, fuga inyectable. Tiempo acelerado x300 |
| Broker MQTT | Intermediario entre TE-01 y el Gateway | Local, puerto 1883, con usuario y contraseña |
| Driver Modbus TCP | Cliente Modbus de Ignition | Dispositivo `PS01`, direcciones escritas a mano (HRF, C, DI) |
| MQTT Engine | Cliente MQTT de Ignition (Cirrus Link) | Crea el proveedor `[MQTT Engine]`; los tags de TE-01 en `[default]` son tags de referencia |
| Proveedor `[default]` | Modelo de datos | UDTs Transmitter y Pump, alarmas, tags calculados |
| Script LineBalance | Detección de fugas por balance | Timer del Gateway cada 2 s, librería `line_balance` |
| Historian | Historia de proceso | Proveedor `PipeCom_Historian` sobre PostgreSQL, por cambio con banda muerta |
| Alarm Journal | Registro de eventos de alarma | Tabla `alarm_events` en `scada_db` |
| Named Query `log_event` | Registro de acciones del operador | Inserta en `operation_events` (sitio, equipo, evento, usuario) |
| Perspective | HMI | Vistas Overview, Alarms, Trends y faceplates por UDT |

## Flujo de un dato

1. El modelo calcula el nivel del tanque y lo escribe en los registros 40001-40002 de PS-01.
2. El driver Modbus lo lee según el tag group del tag (Slow para nivel, Fast para presiones y caudal).
3. El valor llega a `Pipeline/PS-01/LT-101/PV` con calidad y timestamp.
4. Se evalúan las alarmas del UDT contra los setpoints `SP_*`.
5. Si cambió más que la banda muerta, se guarda en el historian.
6. Perspective lo muestra en el faceplate Transmitter.

Para TE-01 el camino es igual, pero el dato entra publicado por MQTT (reporte por cambio) en lugar de consultado por polling.

## Puertos

| Servicio | Puerto |
|---|---|
| Modbus TCP (PS-01) | 5020 |
| MQTT | 1883 |
| Ignition Gateway | 8088 |
| PostgreSQL | 5432 |
