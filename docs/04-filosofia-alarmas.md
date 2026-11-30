# Filosofía de alarmas

Basada en ISA-18.2. Aplica a todas las alarmas del proveedor `[default]`.

## Principios

1. Una alarma existe solo si el operador tiene que hacer algo. Si no hay acción, es un evento o un estado, no una alarma.
2. Cada alarma tiene documentada su causa, su consecuencia y la acción esperada (tabla de abajo).
3. La prioridad depende de la consecuencia si no se actúa y del tiempo disponible para hacerlo.
4. Una sola causa no debería generar varias alarmas. Las alarmas consecuentes se suprimen o se eliminan.

## Prioridades

| Prioridad | Consecuencia si no se actúa | Tiempo de respuesta |
|---|---|---|
| Critical | Riesgo para personas, ambiente o integridad del ducto | Inmediato |
| High | Daño a equipos o pérdida de operación | Menos de 5 min |
| Medium | Operación fuera de lo normal, sin daño inmediato | Menos de 15 min |
| Low | Requiere atención dentro del turno | Turno |

Distribución de referencia: alrededor de 5 % Critical, 15 % High y 80 % entre Medium y Low.

## Configuración estándar

| Tipo | Banda muerta | Retardo de activación | Setpoint |
|---|---|---|---|
| Analógicas (UDT Transmitter) | 1 % del rango | 5 s | Tags `SP_*` del UDT |
| Discrepancia de bomba | – | 10 s | – |
| Pérdida de comunicación | – | 60 s | – |
| Fuga | – | 10 s (5 ciclos de 2 s en el script) | Desbalance > 15 m³/h |

Los setpoints solo los cambia el rol de ingeniería. Todas las alarmas se registran en el Alarm Journal (`alarm_events` en `scada_db`).

## Tabla de alarmas

| Tag | Alarma | Setpoint | Prioridad | Causa probable | Consecuencia | Acción del operador |
|---|---|---|---|---|---|---|
| LT-101 | High-High | 95 % | Critical | Ingreso mayor que el bombeo | Rebose del tanque de succión | Arrancar la segunda bomba; coordinar con el origen para reducir el ingreso |
| LT-101 | High | 90 % | High | Bombas paradas o bombeo insuficiente | Acercarse a rebose | Arrancar bomba o aumentar bombeo |
| LT-101 | Low | 20 % | Medium | Bombeo mayor que el ingreso | Acercarse al disparo por bajo nivel | Parar una bomba |
| LT-101 | Low-Low | 10 % | High | Bombeo sostenido sin ingreso | Cavitación; disparo de bombas al 5 % | Parar las bombas |
| PT-101 | High-High | 480 kPa | Critical | Falla de instrumento o sobrepresión en succión | Daño en la succión | Verificar instrumento y nivel; parar bombas si se confirma |
| PT-101 | High | 450 kPa | High | Igual que High-High | Igual que High-High | Verificar instrumento y nivel |
| PT-101 | Low | 60 kPa | Medium | Bajo nivel en el tanque | Cavitación | Ver LT-101 (consecuente) |
| PT-101 | Low-Low | 40 kPa | High | Bajo nivel en el tanque | Cavitación | Ver LT-101 (consecuente) |
| PT-102 | High-High | 3800 kPa | Critical | Válvula cerrada aguas abajo o bloqueo | Sobrepresión de la línea | Parar las bombas |
| PT-102 | High | 3400 kPa | High | Dos bombas con nivel alto, restricción aguas abajo | Acercarse a la presión máxima | Parar una bomba; verificar válvulas aguas abajo |
| FT-101 | High-High | 390 m³/h | Critical | Caudal sobre el diseño o rotura aguas abajo | Sobrevelocidad, posible fuga | Parar una bomba; comparar con FT_201 |
| FT-101 | High | 380 m³/h | High | Caudal cerca del máximo | Operación fuera de diseño | Reducir bombeo |
| P-101 / P-102 | Fault | Falla = 1 | Medium | Falla eléctrica o mecánica | Pérdida de bombeo | Verificar en campo; arrancar la bomba de respaldo |
| P-101 / P-102 | Mismatch | Cmd ≠ Run, 10 s | Medium | La bomba no respondió al comando | Estado distinto al esperado | Verificar permisivos y campo |
| PS-01 | Comm Loss | Comm_OK = 0, 60 s | Critical | Caída del enlace o del equipo de campo | Sin visibilidad ni control de la estación | Avisar a campo; no operar PS-01 a ciegas |
| Line | Possible Leak | Leak = 1 | Critical | Fuga o error de medición | Derrame | Verificar calidad de FT-101 y FT_201; parar bombeo según procedimiento y notificar |

## Estado actual frente a la filosofía

- La prioridad viene fija del UDT (HH Critical, H High, L Medium, LL High), así que es igual para todos los transmisores. Con eso quedan 6 de 18 alarmas como Critical (33 %), muy por encima del 5 % de referencia. Una racionalización asignaría la prioridad por instancia.
- PT-101 Low y Low-Low son consecuentes de LT-101 Low y Low-Low. Candidatas a supresión por estado.
- Las alarmas que no aplican están anuladas con setpoint −1; sería más claro deshabilitarlas.
- No hay shelving ni supresión implementados.
- El HMI usa un solo estilo de alarma; según ISA-101 cada prioridad debería tener su color.

## Indicadores a vigilar

Con las consultas de `sql/queries.sql` sobre el Alarm Journal:

| Indicador | Referencia |
|---|---|
| Alarmas por operador por hora | Aceptable ~6, máximo manejable ~12 |
| Inundación de alarmas | Más de 10 alarmas en 10 minutos |
| Alarmas más frecuentes (bad actors) | Revisar el top 10 cada semana |
| Alarmas activas por más de 24 h | Ninguna sin justificar |
