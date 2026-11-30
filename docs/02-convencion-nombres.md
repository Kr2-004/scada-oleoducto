# Convención de nombres

## Jerarquía de tags

```
Pipeline / <Sitio> / <Equipo> / <Señal>
```

| Nivel | Valores | Ejemplo |
|---|---|---|
| Sitio | `PS-01` estación de bombeo · `TE-01` terminal de entrega · `Line` cálculos de toda la línea | `Pipeline/PS-01` |
| Equipo | Identificador de instrumento o equipo | `Pipeline/PS-01/LT-101` |
| Señal | Miembro del UDT | `Pipeline/PS-01/LT-101/PV` |

## Identificadores de instrumento

Basados en ISA-5.1: letras de función + número de lazo.

| Letras | Significado |
|---|---|
| LT | Transmisor de nivel |
| PT | Transmisor de presión |
| FT | Transmisor de caudal |
| FQ | Totalizador de caudal |
| P | Bomba |

El número indica el sitio: **1xx** para PS-01 y **2xx** para TE-01. Dentro del sitio se numera en el sentido del flujo (PT-101 succión, PT-102 descarga).

PS-01 usa guion (`LT-101`) y TE-01 guion bajo (`LT_201`), porque en TE-01 el nombre sale del campo JSON publicado por MQTT. En un sistema real se unificaría con un UDT para los tags MQTT.

## Miembros de UDT

| UDT | Miembro | Descripción |
|---|---|---|
| Transmitter | `PV` | Valor de proceso |
| | `SP_HH`, `SP_H`, `SP_L`, `SP_LL` | Setpoints de alarma (memoria) |
| Pump | `Cmd` | Comando de marcha (escritura) |
| | `Run` | Confirmación de marcha |
| | `Fault` | Falla |
| | `Mismatch` | Comando y estado no coinciden (expresión) |
| | `RunHours` | Horas de operación |

Parámetros de UDT en PascalCase: `Device`, `Address`, `MaxRange`, `Unit`, `TagGroup`, `CmdCoil`, `RunDI`, `FaultDI`.

## Direcciones Modbus (driver de Ignition)

| Prefijo | Tabla | Ejemplo |
|---|---|---|
| `HRF` | Holding register, float de 32 bits | `[PS01]HRF1` = registros 40001-40002 |
| `C` | Coil | `[PS01]C1` = coil 00001 |
| `DI` | Entrada discreta | `[PS01]DI1` = entrada 10001 |

Las direcciones del driver son base 1; en el simulador son base 0 (offset = dirección − 1).

## Tópicos MQTT

| Tópico | Contenido |
|---|---|
| `oleoducto/<Sitio>` | JSON con las señales del sitio |
| `oleoducto/<Sitio>/estado` | `ONLINE` / `OFFLINE`, retenido (Last Will) |

## Alarmas

Nombres fijos: `High-High`, `High`, `Low`, `Low-Low` para analógicas; `Fault`, `Mismatch` para bombas; `Comm Loss`, `Possible Leak` para condiciones de sitio y línea.

## Otros

| Elemento | Convención | Ejemplo |
|---|---|---|
| Tags de prueba | `Testing Tags/<Protocolo>/Test_<Señal>` | `Testing Tags/Modbus/Test_LT01` |
| Vistas | `Faceplates/<UDT>` para vistas reutilizables | `Faceplates/Transmitter` |
| Librería de scripts | snake_case | `line_balance` |
| Timers del Gateway | PascalCase | `LineBalance` |
| Tablas SQL | snake_case | `operation_events` |
| Named Queries | verbo_objeto | `log_event` |
