# Lista de I/O

Ruta base de los tags: `[default]Pipeline/`. AI = entrada analógica, DI = entrada discreta, DO = salida discreta, Calc = calculado en Ignition.

## PS-01 – Estación de bombeo (Modbus TCP, dispositivo PS01)

| Tag | Descripción | Tipo | Dirección | Dato | Rango | Unidad | Tag group | Historian | Alarmas |
|---|---|---|---|---|---|---|---|---|---|
| PS-01/LT-101/PV | Nivel tanque de succión | AI | HRF1 (40001-02) | Float4 | 0–100 | % | Slow | Sí | LL 10 · L 20 · H 90 · HH 95 |
| PS-01/PT-101/PV | Presión de succión | AI | HRF3 (40003-04) | Float4 | 0–500 | kPa | Fast | Sí | LL 40 · L 60 · H 450 · HH 480 |
| PS-01/PT-102/PV | Presión de descarga | AI | HRF5 (40005-06) | Float4 | 0–4000 | kPa | Fast | Sí | H 3400 · HH 3800 |
| PS-01/FT-101/PV | Caudal de salida | AI | HRF7 (40007-08) | Float4 | 0–400 | m³/h | Fast | Sí | H 380 · HH 390 |
| PS-01/P-101/Cmd | Comando marcha P-101 | DO | C1 (00001) | Boolean | 0/1 | – | Default | No | – |
| PS-01/P-101/Run | Marcha P-101 | DI | DI1 (10001) | Boolean | 0/1 | – | Default | Sí | – |
| PS-01/P-101/Fault | Falla P-101 | DI | DI2 (10002) | Boolean | 0/1 | – | Default | Sí | Fault |
| PS-01/P-101/Mismatch | Comando ≠ marcha | Calc | `Cmd != Run` | Boolean | 0/1 | – | – | No | Mismatch (10 s) |
| PS-01/P-102/Cmd | Comando marcha P-102 | DO | C2 (00002) | Boolean | 0/1 | – | Default | No | – |
| PS-01/P-102/Run | Marcha P-102 | DI | DI3 (10003) | Boolean | 0/1 | – | Default | Sí | – |
| PS-01/P-102/Fault | Falla P-102 | DI | DI4 (10004) | Boolean | 0/1 | – | Default | Sí | Fault |
| PS-01/P-102/Mismatch | Comando ≠ marcha | Calc | `Cmd != Run` | Boolean | 0/1 | – | – | No | Mismatch (10 s) |
| PS-01/Comm_OK | Comunicación con PS-01 | Calc | `isGood(LT-101/PV)` | Boolean | 0/1 | – | – | No | Comm Loss (60 s) |

Los setpoints de cada transmisor (`SP_HH`, `SP_H`, `SP_L`, `SP_LL`) son tags de memoria dentro del UDT. Las alarmas L/LL de PT-102 y FT-101 no aplican y están anuladas con setpoint −1.

## TE-01 – Terminal de entrega (MQTT, tópico `oleoducto/TE-01`)

| Tag | Descripción | Tipo | Campo JSON | Dato | Rango | Unidad | Historian | Alarmas |
|---|---|---|---|---|---|---|---|---|
| TE-01/FT_201 | Caudal de llegada | AI | FT_201 | Float4 | 0–400 | m³/h | Sí | – |
| TE-01/PT_201 | Presión de llegada | AI | PT_201 | Float4 | 0–1000 | kPa | Sí | – |
| TE-01/FQ_201 | Volumen entregado (totalizador) | AI | FQ_201 | Float4 | – | m³ | Sí | – |
| TE-01/LT_201 | Nivel tanque de entrega | AI | LT_201 | Float4 | 0–100 | % | Sí | – |

Son tags de referencia a `[MQTT Engine]oleoducto/TE-01/<campo>`.

## Line – Cálculos de línea (script LineBalance)

| Tag | Descripción | Tipo | Origen | Dato | Unidad | Historian | Alarmas |
|---|---|---|---|---|---|---|---|
| Line/Imbalance | FT-101 − FT_201 | Calc | Script, cada 2 s | Float4 | m³/h | Sí | – |
| Line/Count | Ciclos seguidos sobre el umbral | Calc | Script | Int4 | – | Sí | – |
| Line/Leak | Fuga probable | Calc | Script: 5 ciclos con desbalance > 15 m³/h | Boolean | – | Sí | Possible Leak |

## Señales de simulación

Solo existen en el simulador para provocar fallas durante las pruebas; no forman parte del sistema.

| Tag | Dirección | Función |
|---|---|---|
| Testing Tags/Test_Leak | C10 | Inyecta una fuga de 25 m³/h |
| Testing Tags/Modbus/Test_P101_Fault | C11 | Inyecta falla en P-101 |

## Resumen

| Tipo | Cantidad |
|---|---|
| AI Modbus | 4 |
| AI MQTT | 4 |
| DI | 4 |
| DO | 2 |
| Calculados | 6 |
| **Total** | **20** |
