# Puntos a mejorar

Observaciones que salieron del point-to-point y de las pruebas de falla. El laboratorio funciona; esto es lo que cambiaría antes de llevarlo a un sistema real.

## Control y seguridad del proceso

- **Latch de falla en bombas.** Cuando la falla se borra, la bomba vuelve a arrancar sola porque el comando sigue activo. Debería quedar parada hasta un reset del operador. En campo esto va en el PLC; el SCADA solo muestra el estado y manda el reset.
- **Interlock de bajo nivel sin histéresis.** Con LT-101 cerca de 5 % las bombas arrancan y paran en ciclos de pocos segundos. Hace falta una banda (por ejemplo parar en 5 % y permitir arranque sobre 15 %) o un latch.

## Alarmas

- **Alarmas consecuentes.** Un bajo nivel genera 4 alarmas en menos de 40 s: LT-101 L/LL y PT-101 L/LL. La presión de succión depende del nivel, así que PT-101 L/LL no aportan información nueva. Suprimirlas por estado o eliminarlas (ISA-18.2).
- **Mismatch enmascarado.** En el ciclo arranque/paro de bombas el Mismatch nunca dura los 10 s del retardo y la alarma no aparece.
- **Falta alarma de alto nivel en LT_201.** El tanque de entrega llega a 100 % sin avisar.
- **Falta alarma por pérdida de MQTT en TE-01.** El simulador publica el estado OFFLINE (Last Will) pero nada lo vigila.
- **Sample_Tags activo.** "Ramp High Alarm" viene del proveedor de ejemplo de Ignition y aparece cada pocos minutos en la tabla. Deshabilitar el proveedor.
- **Tabla de alarmas sin Clear Time.** Solo muestra la hora de activación; agregar la columna para medir tiempos de retorno.

## Detección de fugas (script line_balance)

- Si FT-101 o FT_201 pierden calidad, el script sale sin escribir y Imbalance/Leak quedan con el último valor como si fueran válidos. Agregar un tag de "detección disponible" con su alarma.
- Line/Count crece sin límite mientras dura la fuga. Limitarlo al valor de persistencia.
- No hay histéresis al borrar: con un desbalance cerca de 15 m³/h la alarma puede activarse y borrarse varias veces.
- Umbral fijo de 15 m³/h: es 8 % del caudal con una bomba y 4 % con dos. Evaluar un umbral relativo al caudal.
- En transitorios FT_201 (MQTT) y FT-101 (Modbus) se leen con un ciclo de desfase y el desbalance aparente llega a ~40 m³/h. Hoy lo cubre la persistencia de 5 ciclos.

## HMI

- **Diseño básico.** El HMI es intencionalmente sencillo porque el objetivo del laboratorio era probar comunicaciones, tags, alarmas e historian. Para un ambiente real habría que rediseñarlo por completo siguiendo ISA-101: jerarquía de pantallas (vista general, estación, detalle), paleta en grises con color solo para alarmas y estados anormales, tendencias embebidas junto a cada variable, navegación entre estaciones, diagramas de proceso (P&ID simplificado del ducto) y faceplates con setpoints, modos y comandos con confirmación.
- **FT-101 muestra -0.0 en reposo.** Agregar corte por bajo caudal.
- **TE-01 no usa faceplate.** Son labels sueltos porque sus tags no son instancias de UDT. Crear un UDT para los tags MQTT y reutilizar el faceplate Transmitter.
- **Faceplate Pump solo indica Fault.** Incluir también el Mismatch en el color de alarma.

## Simulador

- La falla de P-102 no se puede probar: el simulador escribe DI4 = 0 fijo.
