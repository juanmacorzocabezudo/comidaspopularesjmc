# Importación de nóminas

La importación de nóminas carga el Excel de la asesoría en una pantalla de revisión. La **propuesta de asiento global** muestra el importe neto por cuenta de todas las nóminas; el **detalle de asiento por nómina** conserva las líneas editables por trabajador. Al confirmar, se crean las líneas globales en el diario general. **La aplicación no registra el diario**: el usuario lo revisa y lo registra con el proceso estándar de Business Central.

La propuesta global es de solo lectura y usa las mismas sumas que la creación del diario. Tras modificar o dividir un detalle, guarde la línea y use **Actualizar propuesta** si necesita refrescarla. Se muestran las cuentas con importe neto distinto de cero; para corregirlas, modifique el detalle por nómina y vuelva a validar la importación. Si todas las cuentas tienen importe neto cero, no se crea un diario vacío.

## Permisos de nóminas y estructura

Además de los permisos generales y estándar de Business Central que correspondan a cada usuario y empresa, asigne estos conjuntos de forma independiente:

| Conjunto | Acceso previsto |
|---|---|
| `JMC PAYROLL IMPORT` | Configuración, importación y detalle individual de nóminas, incluidas las vinculaciones con contabilidad. |
| `JMC COST STRUCTURE` | Modelo de costes, cálculo, reparto y sus resultados. Sin el permiso de nóminas, oculta las fuentes individuales de personal fijo en el desglose. |
| Ambos | Las dos funciones y el desglose completo de personal. |

El permiso general `JMC CP BASE MGT` no concede acceso directo a esos datos. El cálculo de estructura dispone de lectura indirecta del detalle de nóminas y sus vinculaciones contables. Los usuarios de nóminas solo disponen de acceso indirecto al modelo para invalidar su cálculo al cambiar vinculaciones o consolidar una importación histórica. La sincronización del histórico C01 y la invalidación del modelo tras cambiar recursos usan permisos indirectos sin habilitar la lectura directa del modelo. El permiso de estructura permite eliminar factores de prioridad para poder cambiarlos de nivel mediante su eliminación y creación.

Los permisos de Business Central son **aditivos**: `SUPER` u otros conjuntos pueden conceder acceso adicional. Revise las asignaciones efectivas por empresa y los permisos a diarios, movimientos contables, recursos y otras extensiones, que pueden contener información de personal y no quedan protegidos por estos conjuntos. Los costes C01 aplicados a recetas se consultan mediante sus permisos habituales. El acceso al desglose individual comprueba el permiso de lectura de la tabla de cabeceras de nóminas, no filtros de seguridad por trabajador; no use esta separación para restringir el detalle a determinados empleados.

**Antes de usar esta separación en producción**, compruebe en un entorno de pruebas los accesos con usuarios general, solo nóminas, solo estructura y ambos permisos, incluyendo acceso directo a tablas, cálculo, desglose, análisis y apertura de recetas. La compilación no valida los permisos efectivos ni su comportamiento en ejecución.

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
3. Rellene **Mes** y **Año** en la cabecera con el periodo de las nóminas. Son obligatorios para crear el diario; no se deducen automáticamente de las fechas de cobro ni cambian la fecha contable. Revise el **Estado**, el nombre y el código de gestoría, el recurso relacionado, las fechas y los importes.
4. Si falta un recurso o el código coincide con varios recursos, corrija el ID en la ficha del recurso o seleccione el recurso correcto manualmente en la línea.
5. Pulse **Asientos por recursos** en **Revisar** para ver todas las propuestas generadas para la importación, sin depender de la nómina seleccionada ni del filtro **Ver errores**. Desde el listado, use **Abrir asiento del recurso** para corregir una nómina. En las acciones de cada nómina se mantiene **Asiento por recurso**, que abre directamente esa nómina. También puede usar la subpágina inferior. Las líneas de propuesta se pueden modificar antes de crear el diario.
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

### Corregir el asiento de un recurso

1. Seleccione la nómina que necesita corregir y pulse **Asiento por recurso**. La ventana solo muestra el asiento de esa nómina, aunque el mismo recurso tenga otras nóminas en la importación.
2. Corrija el recurso o la fecha si procede. En el detalle puede modificar conceptos, cuentas, descripciones e importes al debe o al haber, añadir o eliminar líneas y usar **Dividir línea**.
3. Cierre la ventana. Los cambios se guardan en la propuesta individual y la propuesta global se vuelve a cargar; no se edita directamente el detalle ya contabilizado.
4. Pulse **Validar** para actualizar los errores y comprobar el cuadre y las sumas por columna del Excel. Los cambios manuales se mantienen al validar; **Regenerar asiento** los sustituye.

Esta propuesta individual es la que se copia al detalle común por recurso al marcar la importación como procesada o al consolidar una importación histórica. Después de crear el diario o cerrar la importación, **Asiento por recurso** permite consultar el asiento, pero no modificarlo.

### Consulta completa de asientos por recursos

Busque **Nóminas - Asientos por recursos** para consultar el detalle guardado de las importaciones normales procesadas y de las históricas consolidadas, sin filtros iniciales de importación, recurso o periodo. Las propuestas aún no procesadas se revisan y corrigen desde la importación, no en esta lista.

Esta página solo se concede mediante **JMC PAYROLL IMPORT** y exige lectura directa de las cabeceras de nóminas. No se añade al permiso general ni al de estructura; la lectura indirecta utilizada por el cálculo no habilita esta consulta. Siguen aplicándose los permisos adicionales y filtros de seguridad de Business Central.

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

1. Rellene **Mes** y **Año**, pulse **Crear diario** y confirme. Por ejemplo, con **Diciembre** y **2026**, la descripción de las líneas del diario será **Importación de nóminas Diciembre 2026** en la interfaz española y se trasladará al movimiento contable al registrar. Esta descripción se aplica a los nuevos diarios; no modifica diarios ni movimientos ya existentes.
2. La sección configurada debe estar vacía. La aplicación suma los importes por cuenta contable y crea una línea por cuenta para toda la importación, con un único número de documento y la fecha de cobro más reciente de las nóminas. Guarda la plantilla, sección y número de documento en la importación.
   Las cuentas cuyo importe neto sea cero no generan línea; si todas quedan a cero, se debe revisar la propuesta antes de crear el diario.
3. Pulse **Abrir diario** para revisar las líneas creadas. Los asientos todavía no están registrados.
4. Registre el diario con el proceso estándar de Business Central.
5. Cuando el diario se haya registrado, vuelva a la importación y pulse **Marcar como procesado**. En ese momento se guarda el desglose original por nómina, recurso, cuenta y fecha de cobro. Antes de finalizar, se comprueba que las cuentas, los importes netos y la fecha de los movimientos contabilizados coincidan con la propuesta y que no queden líneas del diario de la importación. Si no coinciden, no se marca como procesada.

Una importación en estado **Diario creado** o **Procesado** ya no se puede modificar ni volver a importar.

Las líneas consolidadas del diario no llevan un recurso individual. El detalle se conserva en `JMC Payroll Posting Detail` (tabla 53159), y el cálculo de estructura lo lee indirectamente cuando la importación está procesada. Los nuevos movimientos globales se identifican con el número de importación y se excluyen del gasto general para no sumarlos de nuevo; las demás entradas de la misma cuenta se siguen considerando. El cálculo vuelve a comprobar la conciliación y se detiene ante un diario registrado sin procesar o un movimiento revertido. Las fechas individuales del detalle pueden diferir de la fecha contable global: el cálculo de personal selecciona cada detalle por su fecha original.

Los diarios individuales anteriores a la consolidación siguen usando `JMC Resource No.` en los movimientos contables. Las importaciones globales creadas con la versión intermedia anterior a esta trazabilidad no se identifican con seguridad: no deben marcarse como procesadas con este procedimiento y el cálculo del periodo afectado se detiene para su revisión. No se asigna trazabilidad automáticamente a movimientos ya existentes.

## Importar nóminas ya contabilizadas

1. En **Importaciones de nóminas**, seleccione **Importar histórico de nóminas** y elija el Excel y su hoja. La cabecera queda identificada como **Importación histórica**; el tipo no se puede cambiar después de crearla.
2. Revise las cuentas, el debe/haber y el mapeo de columnas. La columna **VEHÍCULOS** también se importa: asígnele un concepto o márquela como informativa si no debe generar asiento.
3. Pulse **Validar**, corrija los errores y revise las propuestas por trabajador. Se exige un recurso válido y un asiento cuadrado por nómina. Las fechas históricas no tienen que estar dentro del período contable abierto y las cuentas auxiliares históricas pueden estar actualmente bloqueadas o no admitir registro directo, porque no se va a contabilizar.
4. Si cambia el mapeo o la configuración, pulse **Regenerar todos los asientos** y vuelva a validar. En las propuestas históricas se conservan las regularizaciones de signo del Excel: un bruto o una SS empresa negativos invierten el lado habitual configurado. IRPF, retenciones, descuentos, anticipos y deducciones en especie tienen normalmente signo negativo en este formato.
5. Pulse **Consolidar histórico de nóminas**. Se valida de nuevo la importación y se copia el detalle a la tabla común, sin vincular movimientos contables. Los avisos y diferencias de totales requieren confirmación.
6. La importación queda en **Histórico consolidado**, cerrada para edición y regeneración. Consulte su detalle en **Nóminas - Asientos por recursos**.

**El histórico no crea diarios ni inserta, modifica o elimina movimientos de contabilidad.** Crear diario, abrir diario y marcar como procesado no están disponibles para importaciones históricas. Las nóminas ya consolidadas también se tienen en cuenta al detectar duplicados en importaciones posteriores, tanto normales como históricas.

Las importaciones normales e históricas consolidadas se guardan en la tabla común `JMC Payroll Posting Detail` (53159). El cálculo exige que los históricos que afectan al periodo estén consolidados y tengan detalle, pero no exige ni utiliza vínculos contables históricos. Las importaciones mensuales mantienen la comprobación de sus asientos globales y su detalle. El detalle se asigna al periodo por su fecha original.

**Exclusión de cuentas acordada:** si una cuenta aparece en cualquier asiento por recurso, de cualquier fecha y de cualquier importación, se excluyen todos sus movimientos de la búsqueda de contabilidad del cálculo de estructura y de personal, también los que no sean de nóminas. Solo se toma de esa cuenta el detalle por recurso del periodo calculado. Cronus mantiene sus reglas propias. Esta exclusión puede omitir otros gastos de cuentas compartidas y se aplica incluso a periodos anteriores o posteriores al detalle; revisar la configuración de cuentas y los resultados antes de aplicar costes. La tabla de vinculaciones antiguas se conserva por compatibilidad, pero el cálculo ya no la utiliza. Tras actualizar, ejecutar **Calcular todos los costes**; los cálculos antiguos no se pueden simular, recalcular parcialmente ni aplicar con la nueva regla.

### Actualización desde una versión anterior

La actualización de la extensión copia por empresa los movimientos existentes de la antigua tabla `JMC Payroll History Entry` al detalle común, conservando sus claves, importes, recurso y datos de origen. Si detecta un registro de destino incompatible, detiene la actualización. La tabla antigua se conserva temporalmente para la migración y para abrir desgloses de cálculos guardados anteriormente; ya no recibe nuevas nóminas ni se utiliza como fuente del cálculo. Su retirada física requiere una versión posterior una vez verificada la migración.

Las importaciones históricas ya consolidadas no necesitan vinculación contable. Antes de actualizar, haga y compruebe una copia de seguridad de cada empresa, conserve el paquete anterior y pruebe la actualización, las importaciones mensuales, los permisos y los cálculos en una copia de los datos. Si es necesario deshacer la migración, restaure la copia de seguridad junto con la versión anterior; reinstalar el paquete anterior no revierte automáticamente los datos.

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