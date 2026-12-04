# Importación de nóminas

La importación de nóminas carga el Excel de la asesoría en una pantalla de revisión, genera una propuesta de asiento por trabajador y, cuando se confirma, crea las líneas en el diario general. **La aplicación no registra el diario**: el usuario lo revisa y lo registra con el proceso estándar de Business Central.

## Configuración inicial

Busque **Importaciones de nóminas** y abra **Configuración**.

1. En **Diario**, seleccione la **Plantilla diario** y la **Sección diario** donde se crearán las líneas. Cada importación guarda la plantilla y sección configuradas al crearla.
2. Configure la **Nº serie documento** si la sección no tiene una serie propia.
3. Revise la **Tolerancia de cuadre**, usada en las comprobaciones de importes. El valor inicial es 0,01.
4. Use **Inicializar valores por defecto** para crear los conceptos, organismos y mapeos que falten. También completa el debe/haber de los conceptos aún sin inicializar, sin sobrescribir una elección existente.
5. Abra **Cuentas por concepto**, revise el **Debe/Haber** propuesto para cada concepto y asigne una cuenta contable.
6. Abra **Mapeo de columnas** y revise el tratamiento de cada columna del Excel.

En el mapeo, cada columna con importe debe tener un **Tipo concepto** si debe generar líneas contables. Si solo se conserva para consulta y no debe contabilizarse desde esa columna, marque **Informativa**. No marque como informativa una columna cuyo importe deba formar parte del asiento.

Algunas columnas ya tienen un tratamiento predeterminado, como `C.BRUTO`, `SS.EMPRESA`, `TC1`, `IRPF`, `RETENCION`, `LIQUIDO`, `ANTICIPOS`, `C.TOTAL`, `SS.TRAB.`, `BASE S.SOC` y `BASE IRPF`. Las columnas adicionales pueden necesitar configuración según el criterio contable de la empresa. Por ejemplo, `RTOS ESPEC`, `seguro med` y `s.med irpf` deben mapearse a un concepto o marcarse como informativas si no generan asiento. El debe/haber se define en **Cuentas por concepto** y se aplica a todas las líneas generadas para ese concepto, incluidas las contrapartidas.

## Preparar los datos

- Use un fichero **`.xlsx`** con una hoja de nóminas.
- La fila de cabecera se localiza por sus nombres; no tiene que estar en una fila fija. El código del trabajador no lleva cabecera y debe estar justo antes de `TRABAJADOR`.
- Las columnas de nómina se reconocen por su cabecera, por ejemplo `TRABAJADOR`, `N.I.F.`, `TIPO PAGA`, `FECHA COBRO`, `C.BRUTO`, `SS.EMPRESA`, `TC1`, `LIQUIDO` y las columnas adicionales configuradas.
- Cada fila de nómina debe tener código de gestoría, nombre de trabajador y fecha de cobro válida. La fecha puede venir como fecha de Excel o como texto `dd/mm/aaaa`.
- La fila de totales se identifica por el texto exacto `TOTAL EMPRESA` al comienzo de la fila. Si existe, sus totales se usan para comprobar los importes importados.
- Mantenga el código de gestoría como texto para conservar ceros iniciales, por ejemplo `000001`.

Antes de importar, compruebe que los recursos de Business Central tienen informado **ID Gestoría** en su ficha. Ese código relaciona cada fila del Excel con un recurso. Si no se puede encontrar un único recurso, podrá asignarlo manualmente en la pantalla de importación.

### Actualizar los ID Gestoría desde Excel

En la lista de **Recursos**, ejecute **Importar ID Gestoría**. También puede buscar **Importar ID Gestoría de recursos**.

1. Deje activado **Solo simulación** y seleccione el fichero Excel. El proceso lee la hoja **Recurso**, localiza las cabeceras **Nº** e **ID Gestoría** y relaciona cada fila con el número de recurso, no con el nombre.
2. Revise el resumen de recursos que cambiarían, recursos sin cambios y filas sin ID. La simulación no escribe datos.
3. Ejecute otra vez el proceso, desmarque **Solo simulación**, seleccione el fichero y confirme la actualización. Los ID informados sustituyen el valor anterior; las celdas vacías no borran los ID existentes.

Se conservan los ceros iniciales. Los códigos separados por `;`, `y` u `o` se guardan separados por `;`, sin espacios y sin repetir códigos. Por ejemplo, `000176 y 000181` se guarda como `000176;000181`. En este fichero se ha confirmado que `000121 o 000122` debe conservar ambos códigos.

El proceso comprueba todas las filas con ID antes de modificar recursos. Si detecta un recurso inexistente o repetido, un ID no numérico o un valor que supera la longitud del campo, se detiene sin aplicar cambios. Solo actualiza **ID Gestoría**, no crea recursos ni modifica movimientos contables.

La importación normal y la histórica reconocen cualquiera de los ID separados por `;`, comparando códigos completos. Si un mismo ID aparece en varios recursos, no se asigna automáticamente: corrija el dato o seleccione el recurso correcto en la nómina.

## Crear una importación

1. En **Importaciones de nóminas**, seleccione **Importar Excel**.
2. Elija el fichero `.xlsx` de la asesoría. La aplicación crea una importación, lee las nóminas y muestra sus líneas.
3. Revise el **Estado**, el nombre y el código de gestoría, el recurso relacionado, las fechas y los importes.
4. Si falta un recurso o el código coincide con varios recursos, corrija el ID en la ficha del recurso o seleccione el recurso correcto manualmente en la línea.
5. Revise la propuesta de asiento de la nómina seleccionada en la subpágina inferior. Las líneas de propuesta se pueden modificar antes de crear el diario.
6. Use **Regenerar todos los asientos** en la cabecera para reconstruir las propuestas de todas las nóminas de la importación con los importes del Excel y la configuración actual. Se perderán los cambios manuales de todas las propuestas; después, vuelva a validar.

Si vuelve a importar un fichero en una importación que ya tiene líneas, se pedirá confirmación: las líneas actuales se eliminarán y se sustituirán por las del nuevo fichero.

## Validar y revisar

Pulse **Validar**. Para las nóminas que todavía no tienen propuesta, la aplicación genera líneas según el mapeo de columnas y las cuentas configuradas. Después comprueba, entre otros aspectos:

- que cada trabajador tenga un recurso válido;
- que la fecha de cobro esté dentro del periodo permitido;
- que las columnas con importe estén mapeadas;
- que los conceptos tengan cuentas contables válidas;
- que los importes y las líneas de cada documento cuadren;
- que los totales importados coincidan con la fila `TOTAL EMPRESA`, cuando exista;
- que no se dupliquen nóminas.

Use **Ver errores** para filtrar las nóminas con errores o avisos y **Ver todas** para volver a mostrar el conjunto completo. Los errores impiden crear el diario. Los avisos, como una diferencia de totales, requieren confirmación al continuar.

### Corregir mapeos después de validar

Si aparece un mensaje como «La columna `RTOS ESPEC` tiene importe pero no tiene concepto asignado en el mapeo»:

1. Abra **Configuración > Mapeo de columnas**.
2. Busque la columna indicada.
3. Asígnele un **Tipo concepto** y asegúrese de que ese concepto tiene una cuenta en **Cuentas por concepto**; o marque **Informativa** si no debe generar asiento.
4. Use **Regenerar todos los asientos** en la cabecera y confirme. Esta acción vuelve a crear todas las propuestas desde los importes del Excel y la configuración actual, y **pierde los cambios manuales** realizados en ellas.
5. Vuelva a **Validar**.

La validación conserva las propuestas que ya existen; por eso cambiar el mapeo, por sí solo, no añade nuevas líneas a propuestas ya generadas.

## Crear y registrar el diario

Cuando la importación esté validada y no tenga errores:

1. Pulse **Crear diario** y confirme.
2. La sección configurada debe estar vacía. La aplicación crea un documento por nómina en el diario general y guarda la plantilla, sección y números de documento en la importación.
3. Pulse **Abrir diario** para revisar las líneas creadas. Los asientos todavía no están registrados.
4. Registre el diario con el proceso estándar de Business Central.
5. Cuando el diario se haya registrado, vuelva a la importación y pulse **Marcar como procesado**.

Una importación en estado **Diario creado** o **Procesado** ya no se puede modificar ni volver a importar.

Cada línea de diario de nómina guarda el **Código recurso** interno de BC. Al registrar el diario, ese código se copia al campo `JMC Resource No.` de los movimientos de contabilidad (campo 53100 de la extensión 53121, igual que en la rama `Modulo_Estructura`). Esto se aplica a los diarios creados con esta versión; no actualiza movimientos ya registrados.

## Importar el histórico sin duplicar la contabilidad

1. En **Importaciones de nóminas**, seleccione **Importar histórico de nóminas** y elija el Excel y su hoja. La cabecera queda identificada como **Importación histórica**; el tipo no se puede cambiar desde la página.
2. Revise las cuentas, el debe/haber y el mapeo de columnas. La columna **VEHÍCULOS** también se importa: asígnele un concepto o márquela como informativa si no debe generar asiento.
3. Pulse **Validar**, corrija los errores y revise las propuestas por trabajador. Se exige un recurso válido y un asiento cuadrado por nómina. Las fechas históricas no tienen que estar dentro del período contable abierto y las cuentas auxiliares históricas pueden estar actualmente bloqueadas o no admitir registro directo, porque no se va a contabilizar.
4. Si cambia el mapeo o la configuración, pulse **Regenerar todos los asientos** y vuelva a validar. En las propuestas históricas se conservan las regularizaciones de signo del Excel: un bruto o una SS empresa negativos invierten el lado habitual configurado. IRPF, retenciones, descuentos, anticipos y deducciones en especie tienen normalmente signo negativo en este formato.
5. Pulse **Consolidar histórico de nóminas**. Se validan nuevamente las líneas y se copian sus asientos a **Movimientos históricos de nóminas**, con fecha, cuenta, concepto, debe, haber, importe firmado, código interno de recurso, columnas de origen y referencias a la importación y nómina. Los avisos y diferencias de totales requieren confirmación.
6. La importación queda en **Histórico consolidado**, cerrada para edición y regeneración. Puede consultar sus movimientos desde la cabecera o abrir el histórico completo desde la lista o el buscador.

**El histórico no crea diarios ni inserta, modifica o elimina movimientos de contabilidad.** Crear diario, abrir diario y marcar como procesado no están disponibles para importaciones históricas. Las nóminas ya consolidadas también se tienen en cuenta al detectar duplicados en importaciones posteriores, tanto normales como históricas.

El detalle consolidado está en la tabla `JMC Payroll History Entry` (53158), con índices por recurso/fecha/cuenta y cuenta/fecha/recurso. Su campo `JMC Resource No.` contiene el mismo código interno que los movimientos contables normales. La integración con el cálculo de estructura deberá consumir este detalle en lugar de sumar de nuevo el gasto de nómina ya contabilizado; no se ha modificado el cálculo en esta rama.

El fichero **NOMINAS COMIDAS POPULARES - RN 2015-2026 Diciembre.xlsx** proporcionado contiene 499 nóminas con fechas entre el 02/01/2026 y el 30/11/2026, no todo el período indicado en su nombre. Comparado con **Recursos_Produccion.xlsx**, 440 nóminas tienen coincidencia única, 45 usan ID no presentes en ese Excel y 14 usan ID repetidos (`000299` y `000306`). Estos resultados son una comprobación entre ficheros, no del estado actual de los recursos de BC.

## Mensajes habituales

| Mensaje o situación | Qué revisar |
|---|---|
| Una columna con importe no tiene concepto asignado | Configure un tipo de concepto o marque la columna como informativa, según su tratamiento contable. |
| No hay ningún recurso con el ID Gestoría | Informe el mismo código de gestoría en el recurso o asigne el recurso manualmente en la línea. |
| Varios recursos tienen el mismo ID Gestoría | Corrija los códigos duplicados para que el código identifique un único recurso. |
| Una línea no tiene cuenta contable o la cuenta no es válida | Asigne una cuenta al concepto y compruebe que sea una cuenta auxiliar habilitada para registro directo. |
| Los totales no coinciden con `TOTAL EMPRESA` | Compare las nóminas importadas y el total del Excel; el diario solo puede continuar con la confirmación correspondiente. |
| La sección del diario no está vacía | Revise o retire sus líneas antes de crear los asientos de nómina. |