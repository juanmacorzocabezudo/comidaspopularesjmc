# API Dashboard – CP-JMC Base

Documentación completa de las APIs de **solo lectura** que alimentan el dashboard de dirección de Comidas Populares. Está pensada para que quien construye el dashboard (persona o IA) pueda **usarlas y entenderlas sin más contexto**: qué es cada dato, cómo se pide, cómo se relacionan los endpoints y qué fórmulas usar para cada indicador.

- **Versión de la extensión:** CP-JMC Base 27.5.0.69 (Business Central, runtime 16.0)
- **Publisher / grupo / versión de API:** `juanMariaCorzo` / `dashboard` / `v1.0`
- **Endpoints:** 37 (31 páginas OData + 6 queries OData), todos `GET`
- **Ejemplos de llamada listos para ejecutar:** [dashboard-api.http](./dashboard-api.http)

## Índice

1. [Contexto de negocio](#1-contexto-de-negocio)
2. [Acceso y autenticación](#2-acceso-y-autenticación)
3. [Cómo se consulta (OData)](#3-cómo-se-consulta-odata)
4. [Catálogo de endpoints](#4-catálogo-de-endpoints)
5. [Cómo se relacionan los endpoints](#5-cómo-se-relacionan-los-endpoints)
6. [Indicadores: qué endpoint y qué fórmula](#6-indicadores-qué-endpoint-y-qué-fórmula)
7. [Reglas de oro y errores típicos](#7-reglas-de-oro-y-errores-típicos)
8. [Convenciones generales](#convenciones-generales) y detalle de cada endpoint (Ventas, Compras, Ensamblado, Eventos, Maestros, …)

---

## 1. Contexto de negocio

**Comidas Populares** tiene dos líneas de negocio, que BC registra en la dimensión **`LINEA`**:

| Código | Línea | Qué es |
|---|---|---|
| `CATERING` | Catering | Servicio de comidas para **eventos** (bodas, comuniones, empresas…). Se vende por evento: se presupuesta, se acepta, se realiza y se factura. |
| `ALIMENTACION` | Alimentación | Producción y venta de platos cocinados y producto de alimentación a clientes (distribución). |

**Cómo fluye la operación** (todo se introduce en Business Central; el dashboard solo lee):

1. **Ventas.** Un cliente recibe un *presupuesto* (`salesQuoteLines`) → *pedido* (`salesOrderLines`, pendiente) → *albarán* al enviar (`salesShipmentLines`) → *factura* (`salesInvoiceLines`) → en su caso *abono* (`salesCreditMemoLines`). La factura genera un *movimiento de cliente* (`salesEntries`) con importe y vencimiento: de ahí salen los totales de venta y la deuda de clientes.
2. **Compras.** Se compra a proveedores materia prima y producto: *oferta* (`purchaseQuoteLines`) → *pedido* (`purchaseOrderLines`) → *albarán de recepción* (`purchaseReceiptLines`) → *factura* (`purchaseInvoiceLines`) → *abono*. El *movimiento de proveedor* (`purchaseEntries`) da los totales de compra y la deuda con proveedores.
3. **Recetas y ensamblado.** Un producto elaborado tiene una **receta** (`recipes`) con una lista de **componentes** (`recipeLines`: materias primas, recursos y subrecetas). Producir ese producto es un **pedido de ensamblado** (`assemblyOrders` + sus componentes `assemblyOrderLines`); al registrarlo pasa a `postedAssemblyOrders`, y los consumos de materia prima y las salidas de producto terminado quedan en `productionMovements`. No se usa la producción estándar de BC.
4. **Eventos (catering).** Un **evento** (`events`) tiene fecha, cliente, asistentes (adultos y niños), menú (`eventLines`), pan/menaje/suplementos/personal (`eventProductLines`), recursos (`eventResourceLines`) y asignación de personas (`eventResourceAssignments`). Los pedidos, albaranes, facturas y ensamblados del evento llevan su número en `eventNo`. Las facturas y su cobro pendiente por evento están en `eventReceivables`.
5. **Almacén y demanda.** `inventoryStock` da las existencias actuales; `requisitionLines` es la hoja de demanda (qué hay que comprar para los eventos y la producción).

**Estados de un evento** (`events.status`): `Presupuesto`, `Aceptado`, `Rechazado`, `Anulado`, `Realizado`, `Archivado` y `EnProceso`. Para el dashboard se considera **venta firme** un evento `Aceptado`, `EnProceso` o `Realizado`; `Presupuesto` es pipeline; `Rechazado`, `Anulado` y `Archivado` no suman.

> **Supuestos de negocio a confirmar:** la descripción de las dos líneas de negocio, qué estados cuentan como venta firme y que los importes de los eventos están en euros son interpretaciones a partir del código y de lo acordado; confírmalas con dirección antes de publicar cifras.

**Glosario rápido (BC en español → campo de la API):** albarán = shipment/receipt; abono = credit memo; movimiento de cliente/proveedor = ledger entry; hoja de demanda = requisition worksheet; L.M. de ensamblado = lista de materiales (BOM) de la receta; DL / LCY = divisa local (euro); sin IVA = *excl. VAT*; con IVA = *incl. VAT*.

---

## 2. Acceso y autenticación

- **Tipo de acceso:** OAuth2 *client credentials* (servidor a servidor) con una aplicación registrada en Microsoft Entra y dada de alta en BC (página *Microsoft Entra Applications*, estado habilitado). A esa aplicación hay que asignarle el permission set **`JMC DASHBOARD READ`** (id 53181), que es de solo lectura y cubre todos los endpoints de este documento.
- **Obtener el token** (válido ~1 hora; renovar antes de que caduque):

```
POST https://login.microsoftonline.com/{tenantId}/oauth2/v2.0/token
Content-Type: application/x-www-form-urlencoded

grant_type=client_credentials
&client_id={clientId}
&client_secret={clientSecret}
&scope=https://api.businesscentral.dynamics.com/.default
```

- **Usar el token:** cabecera `Authorization: Bearer {access_token}` en cada llamada.
- **⚠ El dashboard web NO debe llamar a BC desde el navegador.** El `client_secret` no puede estar en el código del front. Hace falta un **backend o proxy** (función serverless, API propia…) que guarde el secreto, pida el token, llame a BC y devuelva al front solo los datos ya procesados. Los secretos, el tenant y el client id deben ir en variables de entorno, nunca en el código.
- **URL base de las APIs:**

```
https://api.businesscentral.dynamics.com/v2.0/{tenantId}/{entorno}/api/juanMariaCorzo/dashboard/v1.0/companies({companyId})/{endpoint}
```

  `{entorno}` es el nombre del entorno de BC (p. ej. `Production`). `{companyId}` es el GUID de la empresa: se obtiene una vez con `GET https://api.businesscentral.dynamics.com/v2.0/{tenantId}/{entorno}/api/v2.0/companies` (si la aplicación no tiene permiso para esa llamada estándar, pedirlo al administrador de BC) y se guarda como configuración.
- **Límites de BC:** respuestas de hasta **20 000 registros** por página (seguir `@odata.nextLink`); si BC devuelve **HTTP 429** (demasiadas peticiones), esperar el tiempo indicado en la cabecera `Retry-After` y reintentar. Pocas llamadas con filtros amplios son mejores que muchas pequeñas.

---

## 3. Cómo se consulta (OData)

| Necesidad | Sintaxis | Ejemplo |
|---|---|---|
| Rango de fechas | `$filter=campo ge AAAA-MM-DD and campo le AAAA-MM-DD` | `$filter=postingDate ge 2026-01-01 and postingDate le 2026-01-31` |
| Igualdad de texto/código | comillas simples | `customerNo eq 'C00045'` |
| Booleanos | `true` / `false` | `open eq true` |
| Enums y opciones | el **valor tal cual** entre comillas, con espacios codificados | `documentType eq 'Credit_x0020_Memo'`, `status eq 'Aceptado'` |
| Varios valores | `or` con paréntesis | `(status eq 'Aceptado' or status eq 'Realizado')` |
| Código vacío | cadena vacía | `businessLineCode eq ''` |
| Elegir columnas | `$select=a,b,c` | `$select=documentNo,salesLcy` |
| Limitar | `$top=1000` | |
| Contar | `$count=true` (devuelve `@odata.count`) | `$count=true&$top=1` |
| Ordenar | `$orderby=campo desc` | |
| Paginar | seguir `@odata.nextLink` hasta que no aparezca | |

**Formato de los datos de la respuesta (JSON):**

- Los nombres de campo son `camelCase` en inglés (`postingDate`, `salesLcy`…). Cada respuesta es `{ "value": [ {…}, {…} ] }`.
- **Fechas** `AAAA-MM-DD`. Una fecha **vacía** llega como **`0001-01-01`** (trátala como "sin fecha"). Las fechas/hora van en ISO 8601 UTC (`2026-01-10T09:15:00Z`). Las horas `HH:mm:ss.SSS`.
- **Códigos y textos vacíos** llegan como `""`. **Decimales** como números JSON. **Enums** como texto con los espacios codificados (`Credit_x0020_Memo`); al mostrarlos, sustituir `_x0020_` por un espacio.
- Los **ids** (`id`, un GUID) solo existen en las páginas; sirven como clave única y para *sincronización incremental*: `$filter=lastModifiedDateTime gt 2026-01-10T00:00:00Z`.
- Los endpoints que son **queries** (`salesEntries`, `itemSales`, `itemPurchases`, `inventoryStock`, `productionMovements`, `eventReceivables`) devuelven **filas ya agregadas o unidas**: no tienen `id` ni `lastModifiedDateTime`, y se vuelven a pedir completas por rango de fechas.
- **Siempre filtra por fecha** (cuando el endpoint tenga una). Pedir un endpoint sin filtro puede devolver años de datos.
- Un campo marcado con **⚙** en las tablas de más abajo está **calculado por código**: se devuelve, pero **no se puede usar en `$filter`**.

---

## 4. Catálogo de endpoints

`Tipo`: P = página (detalle fila a fila, con `id`), Q = query (agregada o unida). `Fecha` = campo recomendado para filtrar por rango. `LINEA` = tiene `businessLineCode`/`businessLineName`.

| Endpoint | Tipo | Qué contiene (una fila =) | Fecha | LINEA | Para qué sirve |
|---|---|---|---|---|---|
| **Ventas** | | | | | |
| `salesQuoteLines` | P | línea de presupuesto de venta | `shipmentDate` | Sí | Pipeline comercial |
| `salesOrderLines` | P | línea de pedido de venta **abierto** | `shipmentDate` | Sí | Cartera pendiente de servir y de facturar |
| `salesShipmentLines` | P | línea de albarán de venta | `postingDate` | Sí | Entregas y nivel de servicio |
| `salesInvoiceLines` | P | línea de factura de venta | `postingDate` | Sí | Venta por producto/servicio/cliente/vendedor |
| `salesCreditMemoLines` | P | línea de abono de venta (en negativo) | `postingDate` | Sí | Abonos |
| `salesEntries` | Q | movimiento de cliente (factura/abono) | `postingDate`, `dueDate` | Sí | **Totales de venta y deuda de clientes** |
| `itemSales` | Q | venta de producto por día/producto/cliente/línea | `postingDate` | Sí | **Margen con coste real** |
| **Compras** | | | | | |
| `purchaseQuoteLines` | P | línea de oferta de compra | `expectedReceiptDate` | Sí | Ofertas |
| `purchaseOrderLines` | P | línea de pedido de compra **abierto** | `expectedReceiptDate` | Sí | Pendiente de recibir y de facturar |
| `purchaseReceiptLines` | P | línea de albarán de compra | `postingDate` | Sí | Recepciones |
| `purchaseInvoiceLines` | P | línea de factura de compra | `postingDate` | Sí | Compra por producto/proveedor |
| `purchaseCreditMemoLines` | P | línea de abono de compra (en negativo) | `postingDate` | Sí | Abonos de proveedor |
| `purchaseEntries` | P | movimiento de proveedor (factura/abono) | `postingDate`, `dueDate` | Sí | **Totales de compra y deuda con proveedores** |
| `itemPurchases` | Q | compra de producto por día/producto/proveedor/línea | `postingDate` | Sí | **Coste real por producto** |
| **Ensamblado / producción** | | | | | |
| `assemblyOrders` | P | pedido de ensamblado abierto | `startingDate` | Sí | Producción planificada |
| `assemblyOrderLines` | P | componente de un pedido de ensamblado | `dueDate` | Sí | Consumo previsto vs. consumido |
| `postedAssemblyOrders` | P | pedido de ensamblado registrado | `postingDate` | Sí | Producción realizada |
| `productionMovements` | Q | salidas y consumos agregados | `postingDate` | Sí | Consumo y producción reales con coste |
| **Eventos (catering)** | | | | | |
| `events` | P | cabecera de evento | `eventDate` | `CATERING` fijo | Eventos, asistentes, importes |
| `eventLines` | P | línea de menú del evento | – (por `eventNo`) | `CATERING` fijo | Detalle del menú |
| `eventProductLines` | P | pan/menaje/suplementos/personal/otros del evento | – (por `eventNo`) | `CATERING` fijo | Detalle de productos del evento |
| `eventResourceLines` | P | recurso del evento (persona/máquina) | – (por `eventNo`) | `CATERING` fijo | Recursos presupuestados |
| `eventResourceAssignments` | P | persona/recurso asignado al evento | – (por `eventNo`) | `CATERING` fijo | Asignación real |
| `eventReceivables` | Q | factura de evento y su pendiente de cobro | `postingDate`, `dueDate` | Sí | Facturación y cobros por evento |
| **Maestros** | | | | | |
| `items` | P | producto | `lastDateModified` | Sí | Catálogo, costes y precios |
| `customers` | P | cliente | `lastDateModified` | Sí | Catálogo de clientes |
| `vendors` | P | proveedor | `lastDateModified` | Sí | Catálogo de proveedores |
| `resources` | P | recurso (persona o máquina) | – | Sí | Catálogo de recursos |
| `recipes` | P | receta (producto con lista de materiales) | `lastDateModified` | Sí | Cabecera de receta |
| `recipeLines` | P | componente de una receta | – (por `recipeNo`) | Sí | Estructura de costes de la receta |
| `supplies`, `suppliesByResource` | P | suministros (gas, energía…) y su consumo por recurso | – | No | Costes de suministros |
| `workCenters`, `workCenterLines` | P | centros de trabajo propios y sus recursos | – | No | Costes por centro |
| `standardWorkCenters` | P | centro de trabajo estándar de BC | – | Sí | Puede estar vacío |
| **Almacén y demanda** | | | | | |
| `inventoryStock` | Q | existencias actuales por producto/almacén | – (foto actual) | Sí | Stock |
| `requisitionLines` | P | línea de la hoja de demanda | `dueDate` | Sí | Qué comprar |

---

## 5. Cómo se relacionan los endpoints

Los endpoints no tienen enlaces automáticos: el dashboard los une por estas claves.

| Relación | Claves |
|---|---|
| Pedido → albarán → factura (ventas) | `salesOrderLines.orderNo + lineNo` = `salesShipmentLines.orderNo + orderLineNo` = `salesInvoiceLines.orderNo + orderLineNo`. Además `salesInvoiceLines.shipmentNo + shipmentLineNo` = `salesShipmentLines.shipmentNo + lineNo`. |
| Pedido → albarán → factura (compras) | Igual con `purchaseOrderLines`, `purchaseReceiptLines` (`receiptNo`) y `purchaseInvoiceLines` (`receiptNo + receiptLineNo`). |
| Abono → factura | `salesCreditMemoLines.appliesToDocNo` = `salesInvoiceLines.invoiceNo` |
| Línea de factura → movimiento contable | `salesInvoiceLines.invoiceNo` = `salesEntries.documentNo` (ídem compras: `purchaseInvoiceLines.invoiceNo` = `purchaseEntries.documentNo`) |
| Todo lo de un evento | `eventNo` une `events`, `eventLines`, `eventProductLines`, `eventResourceLines`, `eventResourceAssignments`, `eventReceivables`, `salesQuoteLines`, `salesOrderLines`, `salesShipmentLines`, `salesInvoiceLines`, `salesCreditMemoLines`, `assemblyOrders`, `postedAssemblyOrders` y `requisitionLines`. (Compras no tiene `eventNo`.) |
| Producto | `itemNo` (en líneas, `inventoryStock`, `itemSales`, `itemPurchases`, `productionMovements`) = `items.itemNo` = `recipes.recipeNo` = `assemblyOrders.itemNo` = `recipeLines.recipeNo` |
| Componente de receta | `recipeLines.componentNo` = `items.itemNo` (si `assemblyBom = true` es a su vez otra receta: `recipes.recipeNo`) |
| Pedido de ensamblado | `assemblyOrders.orderNo` = `assemblyOrderLines.orderNo` = `postedAssemblyOrders.orderNo` = `productionMovements.assemblyOrderNo` |
| Ensamblado ↔ pedido de venta | `assemblyOrders.associatedOrderNo + associatedOrderLineNo` = `salesOrderLines.orderNo + lineNo` |
| Cliente / proveedor / recurso | `customerNo` / `vendorNo` / `resourceNo` = `customers.customerNo` / `vendors.vendorNo` / `resources.resourceNo` |
| Línea de negocio | `businessLineCode` (`CATERING` / `ALIMENTACION`) es común a casi todos los endpoints |

---

## 6. Indicadores: qué endpoint y qué fórmula

Todos los importes salen en **euros (LCY) sin IVA** salvo los que dicen *con IVA*. Siempre con filtro de fechas.

### Ventas
| Indicador | Endpoint | Cálculo |
|---|---|---|
| **Ventas netas del periodo** | `salesEntries` | `Σ salesLcy` con `postingDate` en el rango (los abonos ya restan) |
| Ventas por línea / cliente / vendedor | `salesEntries` | Agrupar por `businessLineCode` / `customerNo` / `salespersonCode` |
| Ventas por producto o servicio | `salesInvoiceLines` (+ `salesCreditMemoLines`) | `Σ amountExclVatLcy` agrupando por `itemNo`/`lineType`. Incluye servicios, recursos y cuentas |
| **Deuda de clientes (por cobrar)** | `salesEntries` | `Σ remainingAmountInclVatLcy` con `open eq true` (**incluye IVA**) |
| Deuda vencida y antigüedad | `salesEntries` | Igual, repartiendo por `dueDate` frente a hoy (vencida: `dueDate < hoy`; tramos 0‑30‑60‑90 días) |
| **Cartera de pedidos pendientes de servir** | `salesOrderLines` | `Σ outstandingAmountExclVatLcy` |
| Servido pendiente de facturar | `salesOrderLines` | `Σ shippedNotInvoicedAmountExclVatLcy` |
| **Margen bruto de producto** | `itemSales` | `margen = Σ salesAmountActual + Σ costAmountActual` (el coste viene en **negativo**); `margen % = margen / Σ salesAmountActual` |
| Nivel de servicio | `salesShipmentLines` | % de líneas con `shipmentDate ≤ promisedDeliveryDate` (ignorar fechas `0001-01-01`); usar todas las líneas, incluidas las de `correction = true` (cantidad negativa), para las unidades netas |
| Pipeline de presupuestos | `salesQuoteLines` | `Σ amountExclVatLcy` con `quoteAccepted eq false` y `quoteValidUntilDate ≥ hoy` |

### Compras
| Indicador | Endpoint | Cálculo |
|---|---|---|
| **Compras netas del periodo** | `purchaseEntries` | `Σ purchaseLcy` (abonos ya restan) |
| Compras por proveedor / línea | `purchaseEntries` | Agrupar por `vendorNo` / `businessLineCode` |
| **Deuda con proveedores** | `purchaseEntries` | `Σ remainingAmountInclVatLcy` con `open eq true` (**con IVA**) |
| **Pedidos pendientes de recibir** | `purchaseOrderLines` | `Σ outstandingAmountExclVatLcy` |
| Recibido pendiente de facturar | `purchaseOrderLines` | `Σ receivedNotInvoicedAmountExclVatLcy` |
| **Coste real y precio medio por producto** | `itemPurchases` | `precio medio = Σ purchaseAmountActual / Σ invoicedQuantity` |
| Compra por producto/servicio (con servicios) | `purchaseInvoiceLines` (+ abonos) | `Σ amountExclVatLcy` |

### Producción y almacén
| Indicador | Endpoint | Cálculo |
|---|---|---|
| Producción planificada vs. realizada | `assemblyOrders` | `quantity` frente a `assembledQuantity`; pendiente = `remainingQuantity`; coste = `costAmount` |
| Producción realizada (histórico) | `postedAssemblyOrders` | `Σ quantity`, `Σ costAmount` con `reversed eq false` |
| **Consumo real de materia prima** | `productionMovements` | Filas `movementType = Assembly Consumption`: `Σ quantity` (negativo) y `Σ costAmountActual` |
| Desviación receta vs. real | `recipeLines` + `productionMovements` | `quantityPer × cantidad producida` frente a consumo real por `componentNo` |
| Coste de una receta | `recipes` / `recipeLines` | `recipes.unitCost`, `standardCost`; detalle por componente en `recipeLines.calculatedCost` y `costImportance` |
| **Existencias** | `inventoryStock` | `Σ stockQuantity` por `itemNo`/`locationCode`. Valor aproximado = `stockQuantity × items.unitCost` |
| Necesidades de compra | `requisitionLines` | `neededQuantity`, `stockQuantity`, `differenceQuantity` por `itemNo` y `dueDate` |

### Eventos (catering)
| Indicador | Endpoint | Cálculo |
|---|---|---|
| Nº de eventos y asistentes | `events` | Contar filas / `Σ attendees` por `eventDate` y `status` |
| **Venta firme de eventos** | `events` | `Σ contractedAmountExclVatLcy` con `status` ∈ {`Aceptado`, `EnProceso`, `Realizado`} |
| Conversión de presupuestos | `events` | Eventos `Aceptado`+ frente al total de los creados (`creationDate`) |
| **Margen del evento** | `events` | `amountExclVatLcy − totalCostLcy`; por asistente: dividir por `attendees` |
| Facturación por evento | `eventReceivables` | `Σ salesLcy` por `eventNo` |
| **Pendiente de cobro por evento** | `eventReceivables` | `Σ remainingAmountInclVatLcy` con `open eq true` (**con IVA**) |
| Personal y recursos por evento | `eventResourceAssignments`, `eventResourceLines` | Por `eventNo`: `Σ quantity`, `Σ totalCost` |
| Menú / pan / menaje | `eventLines` / `eventProductLines` | Por `eventNo` y `menuType` / `productType` |

**Por línea de negocio:** añade siempre `businessLineCode` como dimensión de agrupación o filtro (`CATERING` / `ALIMENTACION`; vacío = sin línea informada).

---

## 7. Reglas de oro y errores típicos

1. **Totales de venta y compra → siempre `salesEntries` y `purchaseEntries`.** No los obtengas sumando líneas de factura: se contaría dos veces y `itemSales`/`itemPurchases` (solo productos) **no cuadran** con ellos por diseño.
2. **No sumes pedido + albarán + factura.** Son fases de la misma operación. Un pedido abierto (pendiente) y una factura (registrada) se muestran por separado.
3. **Signos.** Ventas y compras positivas, abonos negativos (importes y cantidades de las líneas de abono). Excepción: `itemSales` y `productionMovements` mantienen el signo de BC (ventas y consumos con cantidad/coste **negativos**; el importe de venta `salesAmountActual` es positivo).
4. **IVA.** Todo es sin IVA **salvo** `remainingAmountInclVatLcy` (deuda pendiente) y `amountInclVatLcy` de eventos, que lo incluyen. No restes uno de otro.
5. **Albaranes anulados.** Una anulación crea una línea nueva con `correction = true` y cantidad **negativa** que compensa la original. Suma **todas** las líneas para obtener entregas netas.
6. **Fechas vacías = `0001-01-01`**, no `null`.
7. **Campos ⚙ no se filtran** y los campos de cabecera mostrados en líneas (`customerName`, `salespersonCode`, `orderDate` de ventas…) tampoco: filtra por los campos propios de la línea.
8. **`businessLineName` solo se puede filtrar en las queries** (`salesEntries`, `itemSales`, `itemPurchases`, `inventoryStock`, `productionMovements`, `eventReceivables`); en páginas filtra por `businessLineCode`.
9. **Las líneas de pedido no tienen fecha de registro**: usa `shipmentDate` (ventas) o `expectedReceiptDate` (compras).
10. **`inventoryStock` es una foto del momento**, no admite "existencias a una fecha".
11. **Queries sin `id`.** Para ellas no hay sincronización incremental: vuelve a pedir el rango completo.
12. **Cachea.** Los maestros cambian poco: pídelos con `lastDateModified` o `lastModifiedDateTime` y refresca de forma incremental.

---

## Convenciones generales

> *Este bloque y los siguientes describen en detalle cada endpoint: campos, tipos, significado de los importes y un JSON de ejemplo con datos ficticios.*

| Tema | Regla |
|---|---|
| Importes | Siempre en **divisa local (LCY)** y **sin IVA**. Si un importe incluye IVA, lo dice su nombre (`…InclVat…`). |
| Signo | Ventas y compras en **positivo**, abonos en **negativo** (importes y, en las líneas de abono, también cantidades). Excepción: `itemSales` (ver su sección). |
| Conversión de divisa | En líneas de factura/abono: `Amount / Currency Factor` de la cabecera (0 = divisa local), redondeado a 2 decimales. |
| Pedido → albarán → factura | Son fases de una misma operación: **no sumar sus importes entre sí**. Se relacionan con `orderNo` y `orderLineNo`. |
| No mezclar | Cada endpoint es o *pendiente* (pedidos, ensamblados abiertos) o *registrado* (albaranes, facturas, movimientos). |
| Fechas | Todas son campos filtrables: `$filter=postingDate ge 2026-01-01 and postingDate le 2026-01-31`. |
| Campos de control | Las páginas exponen `id` (SystemId) y `lastModifiedDateTime` (SystemModifiedAt). Las queries (`salesEntries`, `itemSales`, `itemPurchases`) **no** los tienen. |
| Enums | Los espacios y símbolos se codifican OData: `Credit Memo` → `Credit_x0020_Memo`, `G/L Account` → `G_x002F_L_x0020_Account`, `Niño` → `Ni_x00F1_o`. |
| Líneas vacías | Se excluyen las líneas de comentario (tipo en blanco). |
| Paginación | Usar `@odata.nextLink` (BC devuelve páginas de hasta 20 000 registros) o `$top`. |
| Filtros por campos calculados | Los campos calculados por código no admiten `$filter` (se indican con ⚙). |

### Enums

| Campo | Valores |
|---|---|
| `lineType` | `Item`, `Resource`, `G/L Account`, `Fixed Asset`, `Charge (Item)`, `Allocation Account` (en ensamblado: `Item`, `Resource`) |
| `documentType` (movimientos) | `Invoice`, `Credit Memo` |
| `orderStatus` (pedidos de venta/compra) | `Open`, `Released`, `Pending Approval`, `Pending Prepayment` |
| `status` (pedido de ensamblado) | `Open`, `Released` |
| `status` / `eventStatus` (evento) | `Presupuesto`, `Aceptado`, `Rechazado`, `Anulado`, `Realizado`, `Archivado`, `EnProceso` (campo Option: comprobar en la primera llamada si BC devuelve el nombre o el texto "En proceso") |
| `timeSlot` (evento) | ` `, `Desayuno`, `Almuerzo`, `Comida`, `Merienda`, `Cena`, `Recena`, `Madrugada` |
| `menuType` (línea de evento) | `Adulto`, `Niño`, `Otros` |
| `bomStatus` (receta) | `Under Construction`, `Certificated`, `Block` |
| `productType` (producto de evento) | `Personal`, `Otros`, `Menaje`, `Suplementos`, `Pan` |
| `resourceType` (recurso de evento) | `Persona`, `Maquina` |
| `movementType` (`productionMovements`) | `Assembly Output`, `Assembly Consumption` |

### Cómo usar cada fuente de totales

- **Totales de ventas y de compras:** `salesEntries` y `purchaseEntries` (movimientos de cliente/proveedor). Incluyen servicios, recursos y cuentas contables.
- **Margen y coste real por producto:** `itemSales` e `itemPurchases`. Solo recogen productos, así que **no tienen por qué cuadrar** con los movimientos de cliente/proveedor.
- **Detalle por línea:** endpoints `…Lines`.

---

## Línea de negocio (LINEA)

Todos los endpoints incluyen dos campos que identifican la línea de negocio (`CATERING` o `ALIMENTACION`):

| Campo | Tipo | Significado |
|---|---|---|
| `businessLineCode` | Code | Código del valor de la dimensión `LINEA`. **Vacío si no está informada.** |
| `businessLineName` | Text | Nombre de ese valor en la tabla Dimension Value. Vacío si no hay código. |

LINEA es la dimensión global 1, así que el origen es el campo guardado de dimensión de cada registro (el de la **línea** en los documentos con líneas). Cada documento tiene una sola línea de negocio.

| Endpoint | Origen de `businessLineCode` | `$filter` en `businessLineCode` | `$filter` en `businessLineName` |
|---|---|---|---|
| `salesOrderLines`, `salesShipmentLines`, `salesInvoiceLines`, `salesCreditMemoLines` | `Shortcut Dimension 1 Code` de la línea | Sí | No |
| `purchaseOrderLines`, `purchaseReceiptLines`, `purchaseInvoiceLines`, `purchaseCreditMemoLines` | `Shortcut Dimension 1 Code` de la línea | Sí | No |
| `assemblyOrderLines` | `Shortcut Dimension 1 Code` de la línea | Sí | No |
| `assemblyOrders`, `postedAssemblyOrders` | `Shortcut Dimension 1 Code` de la cabecera | Sí | No |
| `salesEntries`, `purchaseEntries` | `Global Dimension 1 Code` del movimiento | Sí | `salesEntries` sí; `purchaseEntries` no |
| `itemSales`, `itemPurchases` | `Global Dimension 1 Code` del Value Entry. **Forma parte de la agrupación**: un mismo producto/cliente/día con dos líneas sale en dos filas | Sí | Sí |
| `events`, `eventLines` | **Constante `CATERING`** (el evento no tiene dimensión; los eventos son siempre catering) | No (valor calculado) | No |
| `eventProductLines`, `eventResourceLines`, `eventResourceAssignments` | **Constante `CATERING`** | No (valor calculado) | No |
| `eventReceivables` | `Global Dimension 1 Code` del movimiento de cliente | Sí | Sí |
| `items`, `customers`, `vendors`, `resources`, `recipes`, `standardWorkCenters` | `Global Dimension 1 Code` del maestro (dimensión predeterminada) | Sí | No |
| `recipeLines` | `Global Dimension 1 Code` del producto padre (la receta) | No (valor calculado) | No |
| `salesQuoteLines`, `purchaseQuoteLines`, `requisitionLines` | `Shortcut Dimension 1 Code` de la línea | Sí | No |
| `inventoryStock`, `productionMovements` | `Global Dimension 1 Code` del movimiento de producto / value entry. **Forma parte de la agrupación** | Sí | Sí |
| `supplies`, `suppliesByResource`, `workCenters`, `workCenterLines` | **No tienen** los campos `businessLine…` (catálogos de costes sin dimensión) | – | – |

Ejemplo: `…/salesInvoiceLines?$filter=postingDate ge 2026-01-01 and postingDate le 2026-01-31 and businessLineCode eq 'CATERING'`

```json
{ "businessLineCode": "CATERING", "businessLineName": "Catering" }
```

---

## Ventas

### `salesOrderLines` — líneas de pedidos de venta abiertos
`GET …/salesOrderLines` · Página 53164 · Tabla Sales Line (tipo Order) + cabecera.

| Campo | Tipo | Descripción |
|---|---|---|
| id | Guid | SystemId |
| orderNo, lineNo | Code, Integer | Pedido y línea |
| customerNo, customerName | Code, Text | Cliente (nombre desde cabecera) |
| orderStatus | Enum | Estado del pedido |
| externalDocumentNo | Code | Nº documento externo |
| orderDate | Date | Fecha del pedido (cabecera; no filtrable) |
| shipmentDate, requestedDeliveryDate, promisedDeliveryDate | Date | Fechas de envío, solicitada y prometida |
| lineType, itemNo, description | Enum, Code, Text | Tipo, número y descripción de línea |
| unitOfMeasureCode, locationCode, currencyCode | Code | |
| quantity, quantityShipped, quantityInvoiced | Decimal | Cantidades pedida, enviada y facturada |
| outstandingQuantity | Decimal | Pendiente de enviar |
| qtyShippedNotInvoiced | Decimal | Enviada y no facturada |
| outstandingAmountExclVatLcy | Decimal ⚙ | Importe pendiente de enviar, LCY sin IVA (`Outstanding Amount (LCY) / (1 + IVA%)`) |
| shippedNotInvoicedAmountExclVatLcy | Decimal | Importe enviado no facturado, LCY sin IVA |
| eventNo, eventLineNo | Code, Integer | Evento relacionado |
| lastModifiedDateTime | DateTime | |

Incluye las líneas ya enviadas pero pendientes de facturar (`qtyShippedNotInvoiced > 0`).

```json
{
  "id": "8f1d2c3e-1a2b-4c5d-9e8f-0123456789ab",
  "orderNo": "PV-00123", "lineNo": 10000,
  "customerNo": "C00045", "customerName": "Cliente Ficticio S.L.",
  "orderStatus": "Released", "externalDocumentNo": "REF-889",
  "orderDate": "2026-01-05", "shipmentDate": "2026-01-20",
  "requestedDeliveryDate": "2026-01-20", "promisedDeliveryDate": "0001-01-01",
  "lineType": "Item", "itemNo": "P0100", "description": "Paella mixta 10 raciones",
  "unitOfMeasureCode": "UD", "locationCode": "CENTRAL", "currencyCode": "",
  "quantity": 50, "quantityShipped": 20, "quantityInvoiced": 10,
  "outstandingQuantity": 30, "qtyShippedNotInvoiced": 10,
  "outstandingAmountExclVatLcy": 450.00, "shippedNotInvoicedAmountExclVatLcy": 150.00,
  "eventNo": "EV-000123", "eventLineNo": 20000,
  "lastModifiedDateTime": "2026-01-10T09:15:00Z"
}
```

### `salesShipmentLines` — albaranes de venta registrados
Página 53165 · Sales Shipment Line + cabecera. Las líneas de albarán **no tienen importe**: solo cantidades.

| Campo | Tipo | Descripción |
|---|---|---|
| id | Guid | |
| shipmentNo, lineNo | Code, Integer | Albarán y línea |
| postingDate | Date | Fecha de registro |
| customerNo, customerName | Code, Text | |
| orderNo, orderLineNo | Code, Integer | Pedido y línea de origen |
| lineType, itemNo, description, unitOfMeasureCode, locationCode | | |
| quantity | Decimal | Cantidad enviada |
| quantityInvoiced | Decimal | Facturada |
| qtyShippedNotInvoiced | Decimal | Enviada no facturada |
| shipmentDate, requestedDeliveryDate, promisedDeliveryDate | Date | Para medir el servicio |
| **correction** | Boolean | **`true` = línea de anulación (undo shipment)**. BC no marca la línea original: crea una línea nueva con `correction = true` y cantidad **negativa** que la compensa. Para obtener entregas reales netas, suma todas las líneas (originales + anulaciones); el indicador permite identificar y excluir las anulaciones de otros análisis (p. ej. nº de albaranes) |
| eventNo, eventLineNo | Code, Integer | |
| lastModifiedDateTime | DateTime | |

```json
{ "shipmentNo": "ALB-00456", "lineNo": 10000, "postingDate": "2026-01-20",
  "customerNo": "C00045", "customerName": "Cliente Ficticio S.L.",
  "orderNo": "PV-00123", "orderLineNo": 10000, "lineType": "Item", "itemNo": "P0100",
  "description": "Paella mixta 10 raciones", "unitOfMeasureCode": "UD", "locationCode": "CENTRAL",
  "quantity": 20, "quantityInvoiced": 10, "qtyShippedNotInvoiced": 10,
  "shipmentDate": "2026-01-20", "requestedDeliveryDate": "2026-01-20",
  "promisedDeliveryDate": "2026-01-21", "correction": false,
  "eventNo": "EV-000123", "eventLineNo": 20000 }
```

### `salesInvoiceLines` — líneas de facturas de venta registradas
Página 53166 · Sales Invoice Line + cabecera.

| Campo | Tipo | Descripción |
|---|---|---|
| id | Guid | |
| invoiceNo, lineNo | Code, Integer | |
| postingDate | Date | |
| customerNo, customerName | Code, Text | |
| salespersonCode | Code | Vendedor (cabecera; no filtrable) |
| lineType, itemNo, description, unitOfMeasureCode | | Incluye servicios, recursos y cuentas |
| quantity | Decimal | |
| currencyCode, currencyFactor | Code, Decimal | Divisa del documento (factor 0 = LCY) |
| amountExclVatLcy | Decimal ⚙ | Importe de línea sin IVA en LCY |
| orderNo, orderLineNo, shipmentNo, shipmentLineNo | | Trazabilidad |
| eventNo, eventLineNo | | |
| lastModifiedDateTime | DateTime | |

```json
{ "invoiceNo": "FV-2026-0034", "lineNo": 10000, "postingDate": "2026-01-22",
  "customerNo": "C00045", "customerName": "Cliente Ficticio S.L.", "salespersonCode": "JM",
  "lineType": "Item", "itemNo": "P0100", "description": "Paella mixta 10 raciones",
  "unitOfMeasureCode": "UD", "quantity": 10, "currencyCode": "", "currencyFactor": 0,
  "amountExclVatLcy": 300.00, "orderNo": "PV-00123", "orderLineNo": 10000,
  "shipmentNo": "ALB-00456", "shipmentLineNo": 10000, "eventNo": "EV-000123", "eventLineNo": 20000 }
```

### `salesCreditMemoLines` — líneas de abonos de venta registrados
Página 53167. Igual que `salesInvoiceLines` con estas diferencias: `creditMemoNo` en lugar de `invoiceNo`, añade `appliesToDocNo` (factura que se abona), `quantity` y `amountExclVatLcy` van en **negativo**, `eventNo` viene de la cabecera y no tiene `orderNo`/`shipmentNo`.

```json
{ "creditMemoNo": "AB-2026-0005", "lineNo": 10000, "postingDate": "2026-01-25",
  "customerNo": "C00045", "customerName": "Cliente Ficticio S.L.", "salespersonCode": "JM",
  "appliesToDocNo": "FV-2026-0034", "lineType": "Item", "itemNo": "P0100",
  "description": "Paella mixta 10 raciones", "unitOfMeasureCode": "UD", "quantity": -2,
  "currencyCode": "", "currencyFactor": 0, "amountExclVatLcy": -60.00, "eventNo": "EV-000123" }
```

### `salesEntries` — movimientos de cliente (facturas y abonos) · **fuente de totales y deuda**
`GET …/salesEntries` · Query 53168 · Cust. Ledger Entry (Invoice y Credit Memo) + Detailed Cust. Ledg. Entry.

| Campo | Tipo | Descripción |
|---|---|---|
| entryNo | Integer | Nº de movimiento |
| customerNo, customerName, salespersonCode | | |
| postingDate, documentDate, **dueDate** | Date | Fechas |
| documentType | Enum | `Invoice` / `Credit Memo` |
| documentNo, externalDocumentNo, description, currencyCode | | |
| **salesLcy** | Decimal | Ventas en LCY **sin IVA**. Positivo en facturas, negativo en abonos |
| **remainingAmountInclVatLcy** | Decimal | **Pendiente de cobro en LCY, con IVA** (suma de movimientos de detalle). Positivo en facturas, negativo en abonos |
| open, reversed | Boolean | Abierto / revertido |

```json
{ "entryNo": 10234, "customerNo": "C00045", "customerName": "Cliente Ficticio S.L.",
  "salespersonCode": "JM", "postingDate": "2026-01-22", "documentDate": "2026-01-22",
  "dueDate": "2026-02-21", "documentType": "Invoice", "documentNo": "FV-2026-0034",
  "externalDocumentNo": "", "description": "Factura FV-2026-0034", "currencyCode": "",
  "salesLcy": 1000.00, "remainingAmountInclVatLcy": 1210.00, "open": true, "reversed": false }
```

### `itemSales` — ventas de producto con coste real (Value Entry, tipo Sale)
`GET …/itemSales` · Query 53169 · Value Entry (Sale, origen cliente) + Customer + Item + Item Category. **Agregado** por fecha, producto y cliente. Solo para margen con coste real; solo productos.

| Campo | Tipo | Descripción |
|---|---|---|
| postingDate | Date | |
| itemNo, itemDescription | Code, Text | |
| itemCategoryCode, itemCategoryName | Code, Text | |
| customerNo, customerName | Code, Text | |
| invoicedQuantity | Decimal | Suma. **Signo BC: negativo en ventas** |
| salesAmountActual | Decimal | Suma de ventas (LCY sin IVA). Positivo en ventas, negativo en abonos |
| costAmountActual | Decimal | Suma del coste real (LCY). **Signo BC: negativo en ventas** |

> Margen = `salesAmountActual + costAmountActual`. Las queries no pueden cambiar el signo, por eso cantidad y coste mantienen el signo de BC en este endpoint.

```json
{ "postingDate": "2026-01-22", "itemNo": "P0100", "itemDescription": "Paella mixta 10 raciones",
  "itemCategoryCode": "PLATOS", "itemCategoryName": "Platos cocinados",
  "customerNo": "C00045", "customerName": "Cliente Ficticio S.L.",
  "invoicedQuantity": -10, "salesAmountActual": 300.00, "costAmountActual": -185.40 }
```

---

## Compras

### `purchaseOrderLines` — líneas de pedidos de compra abiertos
Página 53170 · Purchase Line (tipo Order) + cabecera.

| Campo | Tipo | Descripción |
|---|---|---|
| id | Guid | |
| orderNo, lineNo | Code, Integer | |
| vendorNo, vendorName | Code, Text | |
| orderStatus, vendorOrderNo | Enum, Code | |
| orderDate, expectedReceiptDate, requestedReceiptDate, promisedReceiptDate | Date | |
| lineType, itemNo, description, unitOfMeasureCode, locationCode, currencyCode | | |
| quantity, quantityReceived, quantityInvoiced | Decimal | |
| outstandingQuantity | Decimal | Pendiente de recibir |
| qtyRcdNotInvoiced | Decimal | Recibida no facturada |
| outstandingAmountExclVatLcy | Decimal | Importe pendiente de recibir, LCY sin IVA |
| receivedNotInvoicedAmountExclVatLcy | Decimal | Importe recibido no facturado, LCY sin IVA |
| lastModifiedDateTime | DateTime | |

```json
{ "orderNo": "PC-00077", "lineNo": 10000, "vendorNo": "P00012", "vendorName": "Proveedor Ficticio S.A.",
  "orderStatus": "Released", "vendorOrderNo": "", "orderDate": "2026-01-08",
  "expectedReceiptDate": "2026-01-15", "requestedReceiptDate": "0001-01-01", "promisedReceiptDate": "0001-01-01",
  "lineType": "Item", "itemNo": "M0200", "description": "Arroz bomba 5 kg", "unitOfMeasureCode": "UD",
  "locationCode": "CENTRAL", "currencyCode": "", "quantity": 100, "quantityReceived": 40,
  "quantityInvoiced": 0, "outstandingQuantity": 60, "qtyRcdNotInvoiced": 40,
  "outstandingAmountExclVatLcy": 480.00, "receivedNotInvoicedAmountExclVatLcy": 320.00 }
```

### `purchaseReceiptLines` — albaranes de compra registrados
Página 53171 · Purch. Rcpt. Line + cabecera. Sin importes, solo cantidades.

Campos: `id`, `receiptNo`, `lineNo`, `postingDate`, `vendorNo`, `vendorName`, `orderNo`, `orderLineNo`, `lineType`, `itemNo`, `description`, `unitOfMeasureCode`, `locationCode`, `quantity`, `quantityInvoiced`, `qtyRcdNotInvoiced`, `orderDate`, `expectedReceiptDate`, `requestedReceiptDate`, `promisedReceiptDate`, **`correction`** (`true` = línea de anulación con cantidad negativa que compensa la original; sumar todas las líneas da la recepción neta), `lastModifiedDateTime`.

```json
{ "receiptNo": "ALC-00321", "lineNo": 10000, "postingDate": "2026-01-16",
  "vendorNo": "P00012", "vendorName": "Proveedor Ficticio S.A.", "orderNo": "PC-00077", "orderLineNo": 10000,
  "lineType": "Item", "itemNo": "M0200", "description": "Arroz bomba 5 kg", "unitOfMeasureCode": "UD",
  "locationCode": "CENTRAL", "quantity": 40, "quantityInvoiced": 0, "qtyRcdNotInvoiced": 40,
  "orderDate": "2026-01-08", "expectedReceiptDate": "2026-01-15", "correction": false }
```

### `purchaseInvoiceLines` / `purchaseCreditMemoLines` — líneas registradas
Páginas 53172 / 53173. Misma estructura que las de venta: `invoiceNo` (o `creditMemoNo`), `lineNo`, `postingDate`, `vendorNo`, `vendorName`, `vendorInvoiceNo` (o `vendorCreditMemoNo`), `purchaserCode`, `lineType`, `itemNo`, `description`, `unitOfMeasureCode`, `quantity`, `currencyCode`, `currencyFactor`, `amountExclVatLcy` ⚙, `lastModifiedDateTime`. La factura añade `orderNo`, `orderLineNo`, `receiptNo`, `receiptLineNo`. En el abono, `quantity` y `amountExclVatLcy` son **negativos**.

```json
{ "invoiceNo": "FC-2026-0090", "lineNo": 10000, "postingDate": "2026-01-18",
  "vendorNo": "P00012", "vendorName": "Proveedor Ficticio S.A.", "vendorInvoiceNo": "A-5567",
  "purchaserCode": "", "lineType": "Item", "itemNo": "M0200", "description": "Arroz bomba 5 kg",
  "unitOfMeasureCode": "UD", "quantity": 40, "currencyCode": "", "currencyFactor": 0,
  "amountExclVatLcy": 320.00, "orderNo": "PC-00077", "orderLineNo": 10000,
  "receiptNo": "ALC-00321", "receiptLineNo": 10000 }
```

### `purchaseEntries` — movimientos de proveedor (facturas y abonos) · **fuente de totales y deuda**
Página 53174 · Vendor Ledger Entry (Invoice y Credit Memo).

| Campo | Tipo | Descripción |
|---|---|---|
| id | Guid | |
| entryNo | Integer | |
| vendorNo, vendorName, purchaserCode | | |
| postingDate, documentDate, **dueDate** | Date | |
| documentType | Enum | `Invoice` / `Credit Memo` |
| documentNo, externalDocumentNo, description, currencyCode | | |
| **purchaseLcy** ⚙ | Decimal | Compras en LCY sin IVA. **Positivo en facturas, negativo en abonos** (BC los guarda con el signo contrario; la API lo invierte) |
| **remainingAmountInclVatLcy** ⚙ | Decimal | Pendiente de pago en LCY **con IVA**, con el mismo signo normalizado |
| open, reversed | Boolean | |
| lastModifiedDateTime | DateTime | |

```json
{ "entryNo": 5521, "vendorNo": "P00012", "vendorName": "Proveedor Ficticio S.A.", "purchaserCode": "",
  "postingDate": "2026-01-18", "documentDate": "2026-01-17", "dueDate": "2026-02-17",
  "documentType": "Invoice", "documentNo": "FC-2026-0090", "externalDocumentNo": "A-5567",
  "description": "Factura A-5567", "currencyCode": "", "purchaseLcy": 320.00,
  "remainingAmountInclVatLcy": 387.20, "open": true, "reversed": false }
```

### `itemPurchases` — compras de producto con coste real (Value Entry, tipo Purchase)
Query 53175. **Agregado** por fecha, producto y proveedor. Solo productos.

| Campo | Tipo | Descripción |
|---|---|---|
| postingDate | Date | |
| itemNo, itemDescription, itemCategoryCode, itemCategoryName | | |
| vendorNo, vendorName | | |
| invoicedQuantity | Decimal | Suma. Positivo en compras, negativo en abonos |
| purchaseAmountActual | Decimal | Suma de importe de compra (LCY sin IVA) |
| costAmountActual | Decimal | Suma del coste real (LCY) |

```json
{ "postingDate": "2026-01-18", "itemNo": "M0200", "itemDescription": "Arroz bomba 5 kg",
  "itemCategoryCode": "MATERIAS", "itemCategoryName": "Materias primas",
  "vendorNo": "P00012", "vendorName": "Proveedor Ficticio S.A.",
  "invoicedQuantity": 40, "purchaseAmountActual": 320.00, "costAmountActual": 320.00 }
```

---

## Ensamblado

### `assemblyOrders` — pedidos de ensamblado (tipo Order)
Página 53176.

| Campo | Tipo | Descripción |
|---|---|---|
| id | Guid | |
| orderNo | Code | |
| itemNo, description, locationCode, unitOfMeasureCode | | |
| status | Enum | `Open` / `Released` |
| startingDate, endingDate, dueDate, postingDate | Date | |
| quantity, assembledQuantity, remainingQuantity | Decimal | Total, ensamblada y pendiente |
| unitCost, costAmount | Decimal | Coste (LCY) |
| eventNo | Code | Evento relacionado |
| lastModifiedDateTime | DateTime | |

```json
{ "orderNo": "ENS-00210", "itemNo": "P0100", "description": "Paella mixta 10 raciones",
  "locationCode": "CENTRAL", "unitOfMeasureCode": "UD", "status": "Released",
  "startingDate": "2026-01-19", "endingDate": "2026-01-19", "dueDate": "2026-01-20",
  "postingDate": "2026-01-20", "quantity": 50, "assembledQuantity": 20, "remainingQuantity": 30,
  "unitCost": 18.54, "costAmount": 927.00, "eventNo": "EV-000123" }
```

### `assemblyOrderLines` — componentes
Página 53177. Campos: `id`, `orderNo`, `lineNo`, `parentItemNo`, `parentDescription`, `eventNo` (de la cabecera), `lineType` (`Item`/`Resource`), `componentNo`, `description`, `locationCode`, `unitOfMeasureCode`, `dueDate`, `quantityPer`, `quantity` (necesaria), `consumedQuantity`, `remainingQuantity` (pendiente), `unitCost`, `costAmount`, `lastModifiedDateTime`.

```json
{ "orderNo": "ENS-00210", "lineNo": 10000, "parentItemNo": "P0100", "parentDescription": "Paella mixta 10 raciones",
  "eventNo": "EV-000123", "lineType": "Item", "componentNo": "M0200", "description": "Arroz bomba 5 kg",
  "locationCode": "CENTRAL", "unitOfMeasureCode": "UD", "dueDate": "2026-01-19",
  "quantityPer": 0.1, "quantity": 5, "consumedQuantity": 2, "remainingQuantity": 3,
  "unitCost": 8.00, "costAmount": 40.00 }
```

### `postedAssemblyOrders` — pedidos de ensamblado registrados
Página 53178. Campos: `id`, `postedOrderNo`, `orderNo` (pedido origen), `itemNo`, `description`, `locationCode`, `postingDate`, `startingDate`, `endingDate`, `dueDate`, `unitOfMeasureCode`, `quantity`, `unitCost`, `costAmount`, **`reversed`** (`true` = revertido), `eventNo`, `lastModifiedDateTime`.

```json
{ "postedOrderNo": "ENR-00198", "orderNo": "ENS-00210", "itemNo": "P0100",
  "description": "Paella mixta 10 raciones", "locationCode": "CENTRAL", "postingDate": "2026-01-20",
  "startingDate": "2026-01-19", "endingDate": "2026-01-19", "dueDate": "2026-01-20",
  "unitOfMeasureCode": "UD", "quantity": 20, "unitCost": 18.54, "costAmount": 370.80,
  "reversed": false, "eventNo": "EV-000123" }
```

---

## Eventos
Módulo personalizado de la dependencia **CP - Functionality** (tablas `Evento` y `Lineas Evento`). Los documentos relacionados (pedidos de venta, facturas, albaranes y ensamblados) se cruzan por `eventNo`. Compras no tiene enlace con eventos.

### `events` — cabecera de evento
Página 53179.

| Campo | Tipo | Descripción |
|---|---|---|
| id | Guid | |
| eventNo, description, eventType | Code, Text, Code | |
| status | Enum | Ver tabla de enums |
| customerNo, customerName ⚙, customerType | Code, Text, Code | |
| salespersonCode | Code | |
| creationDate, eventDate, eventTime | Date, Time | `eventDate` es filtrable |
| timeSlot | Enum | Franja horaria |
| totalAdults, totalChildren | Integer | |
| attendees ⚙ | Integer | `totalAdults + totalChildren` |
| contracted | Boolean | Marcado como contratado |
| amountExclVatLcy | Decimal | Importe total del evento sin IVA |
| amountInclVatLcy | Decimal | Importe total con IVA |
| rejectedAmountExclVatLcy | Decimal | Importe rechazado |
| contractedAmountExclVatLcy ⚙ | Decimal | `amountExclVatLcy − rejectedAmountExclVatLcy` |
| depositPaid, depositAmount | Boolean, Decimal | Señal |
| totalCostLcy | Decimal | Coste total |
| lastModifiedDateTime | DateTime | |

Se asume que los importes del evento están en divisa local (la tabla no tiene divisa).

```json
{ "id": "1c2d3e4f-0000-4a5b-8c9d-aabbccddeeff", "eventNo": "EV-000123",
  "description": "Boda García-López", "eventType": "BODA", "status": "Aceptado",
  "customerNo": "C00045", "customerName": "Cliente Ficticio S.L.", "customerType": "PARTICULAR",
  "salespersonCode": "JM", "creationDate": "2025-11-02", "eventDate": "2026-01-20",
  "eventTime": "14:00:00.000", "timeSlot": "Comida", "totalAdults": 80, "totalChildren": 12,
  "attendees": 92, "contracted": true, "amountExclVatLcy": 6500.00, "amountInclVatLcy": 7150.00,
  "rejectedAmountExclVatLcy": 0.00, "contractedAmountExclVatLcy": 6500.00,
  "depositPaid": true, "depositAmount": 1000.00, "totalCostLcy": 4100.00,
  "lastModifiedDateTime": "2026-01-10T09:15:00Z" }
```

### `eventLines` — líneas de menú del evento
Página 53180 · Lineas Evento. No incluye `Productos Evento` ni `Recursos Evento` (ya tienen sus propias APIs en el grupo `events`).

| Campo | Tipo | Descripción |
|---|---|---|
| id | Guid | |
| eventNo, lineNo | Code, Integer | |
| eventDate ⚙, eventStatus ⚙ | Date, Enum | Del evento (no filtrables) |
| menuType | Enum | `Adulto`, `Niño`, `Otros` |
| itemNo, description, chapter | Code, Text, Code | |
| quantity | Decimal | |
| unitPriceExclVat | Decimal | Precio unitario sin IVA |
| vatPct | Decimal | % IVA |
| amountExclVatLcy, amountInclVatLcy | Decimal | Importe de línea sin / con IVA |
| unitCost, totalCost | Decimal | Coste |
| printed | Boolean | Se imprime en el presupuesto |
| comments | Text | |
| lastModifiedDateTime | DateTime | |

```json
{ "eventNo": "EV-000123", "lineNo": 10000, "eventDate": "2026-01-20", "eventStatus": "Aceptado",
  "menuType": "Adulto", "itemNo": "MENU-A1", "description": "Menú adulto completo", "chapter": "MENUS",
  "quantity": 80, "unitPriceExclVat": 65.00, "vatPct": 10, "amountExclVatLcy": 5200.00,
  "amountInclVatLcy": 5720.00, "unitCost": 41.00, "totalCost": 3280.00, "printed": true, "comments": "" }
```

---

## Maestros, recetas y suministros

> Los maestros no incluyen campos calculados (FlowFields) ni datos de contacto. Existencias → `inventoryStock`; saldos → `salesEntries` / `purchaseEntries`.

### `items` — maestro de productos
Página 53183 · Item. Campos: `id`, `itemNo`, `description`, `itemType`, `itemCategoryCode`, `subItemCategoryCode`, `categoryType` (enum JMC), `baseUnitOfMeasure`, `unitPrice`, `unitCost`, `standardCost`, `lastDirectCost`, `costingMethod`, `vendorNo`, `replenishmentSystem`, `safetyStockQuantity`, `reorderPoint`, `netWeight`, `blocked`, `critical`, `recipeLot`, `lastDateModified`, `businessLineCode`, `businessLineName`, `lastModifiedDateTime`. Los costes y precios están en LCY.

```json
{ "itemNo": "P0100", "description": "Paella mixta 10 raciones", "itemType": "Inventory",
  "itemCategoryCode": "PLATOS", "subItemCategoryCode": "ARROCES", "baseUnitOfMeasure": "UD",
  "unitPrice": 30.00, "unitCost": 18.54, "standardCost": 18.00, "lastDirectCost": 18.40,
  "costingMethod": "Average", "vendorNo": "", "replenishmentSystem": "Assembly",
  "blocked": false, "recipeLot": 50, "businessLineCode": "ALIMENTACION", "businessLineName": "Alimentación" }
```

### `customers` — maestro de clientes
Página 53184 · Customer. Campos: `id`, `customerNo`, `name`, `city`, `postCode`, `county`, `countryRegionCode`, `salespersonCode`, `customerType`, `paymentTermsCode`, `paymentMethodCode`, `customerPostingGroup`, `creditLimitLcy`, `blocked`, `lastDateModified`, `businessLineCode`, `businessLineName`, `lastModifiedDateTime`.

```json
{ "customerNo": "C00045", "name": "Cliente Ficticio S.L.", "city": "Valencia", "postCode": "46001",
  "county": "Valencia", "countryRegionCode": "ES", "salespersonCode": "JM", "customerType": "EMPRESA",
  "paymentTermsCode": "30D", "paymentMethodCode": "TRANSF", "customerPostingGroup": "NACIONAL",
  "creditLimitLcy": 5000.00, "blocked": " ", "businessLineCode": "CATERING", "businessLineName": "Catering" }
```

### `vendors` — maestro de proveedores
Página 53186 · Vendor. Campos: `id`, `vendorNo`, `name`, `city`, `postCode`, `county`, `countryRegionCode`, `purchaserCode`, `paymentTermsCode`, `paymentMethodCode`, `vendorPostingGroup`, `blocked`, `lastDateModified`, `businessLineCode`, `businessLineName`, `lastModifiedDateTime`.

```json
{ "vendorNo": "P00012", "name": "Proveedor Ficticio S.A.", "city": "Madrid", "postCode": "28001",
  "county": "Madrid", "countryRegionCode": "ES", "purchaserCode": "", "paymentTermsCode": "60D",
  "paymentMethodCode": "TRANSF", "vendorPostingGroup": "NACIONAL", "blocked": " ",
  "businessLineCode": "", "businessLineName": "" }
```

### `resources` — maestro de recursos
Página 53198 · Resource (no incluye datos personales). Campos: `id`, `resourceNo`, `name`, `resourceType`, `resourceGroupNo`, `baseUnitOfMeasure`, `directUnitCost`, `indirectCostPct`, `unitCost`, `unitPrice`, `vendorNo`, `blocked`, `lastDateModified`, `businessLineCode`, `businessLineName`, `lastModifiedDateTime`.

```json
{ "resourceNo": "R-COCINERO", "name": "Cocinero", "resourceType": "Person", "baseUnitOfMeasure": "HORA",
  "directUnitCost": 14.50, "indirectCostPct": 10, "unitCost": 15.95, "unitPrice": 28.00, "blocked": false,
  "businessLineCode": "CATERING", "businessLineName": "Catering" }
```

### `recipes` — cabecera de receta
Página 53190 · Item donde existe lista de materiales de ensamblado (`Assembly BOM = true`), como la página Receta. Campos: `id`, `recipeNo`, `description`, `itemCategoryCode`, `baseUnitOfMeasure`, `recipeLot` (Lote Receta), `unitLot`, `statisticsLot`, `statisticsUnitOfMeasure`, `bomStatus`, `format`, `percLoss`, `standardCost`, `unitCost`, `fixedBomCost`, `lastDirectCost`, `unitPrice`, `bitesPerTray`, `bitesPerDiner`, `blocked`, `lastDateModified`, `businessLineCode`, `businessLineName`, `lastModifiedDateTime`.

```json
{ "recipeNo": "P0100", "description": "Paella mixta 10 raciones", "recipeLot": 50, "baseUnitOfMeasure": "UD",
  "statisticsLot": 50, "statisticsUnitOfMeasure": "UD", "bomStatus": "Certificated", "percLoss": 3.0,
  "standardCost": 18.00, "unitCost": 18.54, "fixedBomCost": 0, "businessLineCode": "ALIMENTACION" }
```

### `recipeLines` — líneas de receta (L.M. de ensamblado)
Página 53191 · BOM Component. Campos: `id`, `recipeNo` (producto padre), `recipeDescription`, `lineNo`, `lineType`, `componentNo`, `description`, `variantCode`, `unitOfMeasureCode`, `quantityPer`, `quantityPerLot`, `percLoss`, `netAmount`, `unitCost`, `calculatedCost`, `costImportance`, `assemblyBom` (el componente es a su vez una receta), `position`, `resourceUsageType`, `resourceType`, `subcontracted` (maquila), `workCenterCode`, `comment`, `businessLineCode` / `businessLineName` (del producto padre), `lastModifiedDateTime`.

```json
{ "recipeNo": "P0100", "recipeDescription": "Paella mixta 10 raciones", "lineNo": 10000, "lineType": "Item",
  "componentNo": "M0200", "description": "Arroz bomba 5 kg", "unitOfMeasureCode": "KG", "quantityPer": 0.1,
  "quantityPerLot": 5.0, "percLoss": 2.0, "netAmount": 4.90, "unitCost": 1.60, "calculatedCost": 8.00,
  "costImportance": 43.1, "assemblyBom": false, "subcontracted": false, "businessLineCode": "ALIMENTACION" }
```

### `supplies` y `suppliesByResource` — suministros (tablas propias de Alxia)
Páginas 53193 / 53194. **Sin campos `businessLine…`.**
- `supplies`: `id`, `supplyType`, `supplyNo`, `description`, `unitOfMeasure`, `quantity`, `price`, `comment`, `lastModifiedDateTime`.
- `suppliesByResource`: `id`, `resourceNo`, `resourceName`, `supplyType`, `supplyNo`, `description`, `machine`, `supplyUnitOfMeasure`, `resourceUnitOfMeasure`, `quantityPer`, `price`, `cost`, `resourceDirectCost`, `comment`, `lastModifiedDateTime`.

```json
{ "resourceNo": "R-COCINERO", "resourceName": "Cocinero", "supplyType": "Item", "supplyNo": "S0010",
  "description": "Gas butano", "machine": "", "supplyUnitOfMeasure": "KG", "resourceUnitOfMeasure": "HORA",
  "quantityPer": 0.5, "price": 2.10, "cost": 1.05, "resourceDirectCost": 14.50 }
```

### `workCenters` y `workCenterLines` — centros de trabajo (tablas propias de Alxia)
Páginas 53195 / 53196. **Sin campos `businessLine…`.**
- `workCenters`: `id`, `workCenterNo`, `description`, `unitOfMeasure`, `totalCost`, `comment`, `lastModifiedDateTime`.
- `workCenterLines`: `id`, `workCenterNo`, `lineNo`, `lineType`, `resourceNo`, `resourceName`, `quantityPer`, `unitOfMeasure`, `resourceCost`, `cost`, `lastModifiedDateTime`.

```json
{ "workCenterNo": "CT-COCINA", "description": "Cocina central", "unitOfMeasure": "HORA", "totalCost": 62.50 }
```

### `standardWorkCenters` — centros de trabajo estándar de BC
Página 53197 · Work Center. Campos: `id`, `workCenterNo`, `name`, `workCenterGroupCode`, `unitOfMeasureCode`, `capacity`, `efficiency`, `directUnitCost`, `indirectCostPct`, `unitCost`, `blocked`, `lastDateModified`, `businessLineCode`, `businessLineName`, `lastModifiedDateTime`. Puede devolver 0 registros si no se usa producción estándar.

---

## Presupuestos y ofertas

### `salesQuoteLines` — líneas de presupuestos de venta
Página 53185 · Sales Line (tipo Quote) + cabecera. Campos: `id`, `quoteNo`, `lineNo`, `customerNo`, `customerName`, `quoteStatus`, `documentDate`, `quoteValidUntilDate`, `quoteAccepted`, `quoteAcceptedDate`, `shipmentDate`, `requestedDeliveryDate`, `lineType`, `itemNo`, `description`, `unitOfMeasureCode`, `locationCode`, `currencyCode`, `quantity`, **`amountExclVatLcy`** ⚙ (importe de línea sin IVA en LCY, con el `Currency Factor` de la cabecera), `eventNo`, `businessLineCode`, `businessLineName`, `lastModifiedDateTime`.

```json
{ "quoteNo": "PR-00045", "lineNo": 10000, "customerNo": "C00045", "customerName": "Cliente Ficticio S.L.",
  "quoteStatus": "Open", "documentDate": "2026-01-03", "quoteValidUntilDate": "2026-02-03",
  "quoteAccepted": false, "quoteAcceptedDate": "0001-01-01", "shipmentDate": "2026-02-20",
  "lineType": "Item", "itemNo": "P0100", "description": "Paella mixta 10 raciones", "unitOfMeasureCode": "UD",
  "quantity": 80, "amountExclVatLcy": 2400.00, "eventNo": "", "businessLineCode": "CATERING" }
```

### `purchaseQuoteLines` — líneas de ofertas de compra
Página 53187 · Purchase Line (tipo Quote) + cabecera. Campos: `id`, `quoteNo`, `lineNo`, `vendorNo`, `vendorName`, `quoteStatus`, `documentDate`, `orderDate`, `expectedReceiptDate`, `lineType`, `itemNo`, `description`, `unitOfMeasureCode`, `locationCode`, `currencyCode`, `quantity`, `amountExclVatLcy` ⚙, `businessLineCode`, `businessLineName`, `lastModifiedDateTime`.

```json
{ "quoteNo": "OC-00012", "lineNo": 10000, "vendorNo": "P00012", "vendorName": "Proveedor Ficticio S.A.",
  "quoteStatus": "Open", "documentDate": "2026-01-05", "orderDate": "0001-01-01", "expectedReceiptDate": "2026-01-25",
  "lineType": "Item", "itemNo": "M0200", "description": "Arroz bomba 5 kg", "unitOfMeasureCode": "UD",
  "quantity": 200, "amountExclVatLcy": 1000.00, "businessLineCode": "ALIMENTACION" }
```

---

## Almacén, demanda y movimientos de ensamblado

### `inventoryStock` — existencias por producto y almacén
`GET …/inventoryStock` · Query 53188 · Item Ledger Entry abiertos + Item + Item Category. **Agregado** por producto, almacén y línea de negocio.

| Campo | Tipo | Descripción |
|---|---|---|
| itemNo, itemDescription | Code, Text | |
| itemCategoryCode, itemCategoryName | Code, Text | |
| baseUnitOfMeasure | Code | |
| locationCode | Code | Almacén (vacío = sin almacén) |
| stockQuantity | Decimal | Suma de cantidad pendiente (existencias) |
| businessLineCode, businessLineName | Code, Text | |

Es una foto **actual** (no admite fecha). Para existencias a una fecha habría que sumar todos los movimientos hasta ella.

```json
{ "itemNo": "M0200", "itemDescription": "Arroz bomba 5 kg", "itemCategoryCode": "MATERIAS",
  "itemCategoryName": "Materias primas", "baseUnitOfMeasure": "UD", "locationCode": "CENTRAL",
  "stockQuantity": 120, "businessLineCode": "ALIMENTACION", "businessLineName": "Alimentación" }
```

### `requisitionLines` — hoja de demanda
Página 53189 · Requisition Line (todas las hojas). Campos: `id`, `worksheetTemplateName`, `journalBatchName`, `lineNo`, `lineType`, `itemNo`, `description`, `unitOfMeasureCode`, `locationCode`, `quantity`, `neededQuantity`, `stockQuantity`, `purchaseOrdersQuantity`, `differenceQuantity`, `safetyStockQuantity`, `vendorNo`, `vendorName`, `directUnitCost`, `dueDate`, `orderDate`, `eventNo`, `demandOriginNo`, `businessLineCode`, `businessLineName`, `lastModifiedDateTime`. Filtra por `journalBatchName` para elegir la hoja.

```json
{ "worksheetTemplateName": "DEMANDA", "journalBatchName": "ENERO", "lineNo": 10000, "lineType": "Item",
  "itemNo": "M0200", "description": "Arroz bomba 5 kg", "unitOfMeasureCode": "UD", "locationCode": "CENTRAL",
  "quantity": 80, "neededQuantity": 200, "stockQuantity": 120, "purchaseOrdersQuantity": 0,
  "differenceQuantity": 80, "safetyStockQuantity": 20, "vendorNo": "P00012", "vendorName": "Proveedor Ficticio S.A.",
  "directUnitCost": 5.00, "dueDate": "2026-01-18", "orderDate": "2026-01-10", "eventNo": "EV-000123",
  "demandOriginNo": "EV-000123", "businessLineCode": "CATERING" }
```

### `productionMovements` — salidas y consumos de ensamblado
`GET …/productionMovements` · Query 53192 · Value Entry (`Assembly Output` y `Assembly Consumption`) + Item + Item Category. **Agregado** por fecha, tipo, producto, almacén, pedido y línea de negocio.

| Campo | Tipo | Descripción |
|---|---|---|
| postingDate | Date | |
| movementType | Enum | `Assembly Output` (salida) / `Assembly Consumption` (consumo) |
| itemNo, itemDescription, itemCategoryCode, itemCategoryName | | |
| locationCode, assemblyOrderNo | Code | Almacén y pedido de ensamblado |
| quantity | Decimal | Suma. **Signo BC: salidas positivas, consumos negativos** |
| costAmountActual | Decimal | Suma del coste real (LCY). **Signo BC: positivo en salidas, negativo en consumos** |
| businessLineCode, businessLineName | | |

```json
{ "postingDate": "2026-01-20", "movementType": "Assembly Consumption", "itemNo": "M0200",
  "itemDescription": "Arroz bomba 5 kg", "itemCategoryCode": "MATERIAS", "itemCategoryName": "Materias primas",
  "locationCode": "CENTRAL", "assemblyOrderNo": "ENS-00210", "quantity": -2, "costAmountActual": -8.00,
  "businessLineCode": "ALIMENTACION", "businessLineName": "Alimentación" }
```

### Campos nuevos en `assemblyOrders` y `postedAssemblyOrders`
Se añaden **`associatedOrder`** (Boolean), **`associatedOrderNo`** y **`associatedOrderLineNo`**: el pedido de venta y la línea a los que está ligado el ensamblado. Cambio aditivo, compatible con v1.0.

---

## Catering ampliado

Estos endpoints cubren lo que ya ofrecía el grupo `events` (en español y editable), ahora en inglés y de solo lectura; los antiguos siguen existiendo hasta que decidas retirarlos. Las líneas de menú siguen en `eventLines`.

### `eventProductLines` — pan, menaje, suplementos, personal y otros
Página 53199 · Productos Evento. Campos: `id`, `eventNo`, `lineNo`, `eventDate` ⚙, `eventStatus` ⚙, **`productType`** (`Personal`, `Otros`, `Menaje`, `Suplementos`, `Pan`), `productCode`, `description`, `chapter`, `eventTime`, `unitOfMeasure`, `quantity`, `unitPriceExclVat`, `vatPct`, `amountExclVatLcy`, `amountInclVatLcy`, `unitCost`, `totalCost`, `printed`, `comments`, `businessLineCode` (`CATERING`), `businessLineName`, `lastModifiedDateTime`.

```json
{ "eventNo": "EV-000123", "lineNo": 10000, "eventDate": "2026-01-20", "eventStatus": "Aceptado",
  "productType": "Pan", "productCode": "PAN-GAL", "description": "Pan gallego", "chapter": "PAN",
  "eventTime": "13:30:00.000", "unitOfMeasure": "UD", "quantity": 40, "unitPriceExclVat": 1.50, "vatPct": 4,
  "amountExclVatLcy": 60.00, "amountInclVatLcy": 62.40, "unitCost": 0.80, "totalCost": 32.00,
  "printed": true, "businessLineCode": "CATERING", "businessLineName": "Catering" }
```

### `eventResourceLines` — recursos del evento
Página 53200 · Recursos Evento. Campos: `id`, `eventNo`, `lineNo`, `eventDate` ⚙, `eventStatus` ⚙, `lineKind` (`Personal`, `Otros`, `Menaje`, `Suplementos`, `Pan`), `resourceType` (`Persona`, `Maquina`), `resourceNo`, `description`, `chapter`, `eventTime`, `unitOfMeasure`, `quantity`, `unitPriceExclVat`, `vatPct`, `amountExclVatLcy`, `amountInclVatLcy`, `unitCost`, `totalCost`, `printed`, `comments`, `businessLineCode`, `businessLineName`, `lastModifiedDateTime`.

```json
{ "eventNo": "EV-000123", "lineNo": 20000, "eventDate": "2026-01-20", "eventStatus": "Aceptado",
  "lineKind": "Personal", "resourceType": "Persona", "resourceNo": "R-CAMARERO", "description": "Camarero",
  "eventTime": "12:00:00.000", "unitOfMeasure": "HORA", "quantity": 24, "unitPriceExclVat": 22.00,
  "amountExclVatLcy": 528.00, "amountInclVatLcy": 580.80, "unitCost": 14.00, "totalCost": 336.00,
  "businessLineCode": "CATERING", "businessLineName": "Catering" }
```

### `eventResourceAssignments` — asignación de recursos
Página 53201 · Asignacion Recursos Eventos. Campos: `id`, `eventNo`, `lineNo`, `eventDate` ⚙, `eventStatus` ⚙, `resourceNo`, `description`, `eventTime`, `unitOfMeasure`, `quantity`, `unitCost`, `taskDone`, `sortOrder`, `comments`, `businessLineCode`, `businessLineName`, `lastModifiedDateTime`.

```json
{ "eventNo": "EV-000123", "lineNo": 10000, "eventDate": "2026-01-20", "eventStatus": "Aceptado",
  "resourceNo": "R-CAMARERO", "description": "Camarero sala", "eventTime": "12:00:00.000",
  "unitOfMeasure": "HORA", "quantity": 8, "unitCost": 14.00, "taskDone": "Servicio de sala", "sortOrder": 1,
  "businessLineCode": "CATERING", "businessLineName": "Catering" }
```

### `eventReceivables` — facturas y pendientes de cobro por evento
`GET …/eventReceivables` · Query 53202 · Cust. Ledger Entry (solo `Invoice`) + Sales Invoice Header con `NoEvento` + Evento + detalle de movimientos. Solo facturas ligadas a un evento (los abonos no se incluyen).

| Campo | Tipo | Descripción |
|---|---|---|
| entryNo, invoiceNo | Integer, Code | Movimiento y factura |
| eventNo, eventDescription | Code, Text | Evento |
| eventDate, eventStatus | Date, Option | Del evento |
| customerNo, customerName | | |
| postingDate, **dueDate** | Date | |
| **salesLcy** | Decimal | Importe de la factura, LCY sin IVA |
| **remainingAmountInclVatLcy** | Decimal | **Pendiente de cobro, LCY con IVA** |
| open, reversed | Boolean | Pendiente de pago = `open eq true` |
| businessLineCode, businessLineName | | |

```json
{ "entryNo": 10234, "invoiceNo": "FV-2026-0034", "eventNo": "EV-000123", "eventDescription": "Boda García-López",
  "eventDate": "2026-01-20", "eventStatus": "Realizado", "customerNo": "C00045",
  "customerName": "Cliente Ficticio S.L.", "postingDate": "2026-01-22", "dueDate": "2026-02-21",
  "salesLcy": 6500.00, "remainingAmountInclVatLcy": 3575.00, "open": true, "reversed": false,
  "businessLineCode": "CATERING", "businessLineName": "Catering" }
```

---

## Notas técnicas

- Todos los endpoints tienen `DataAccessIntent = ReadOnly` y solo admiten `GET`.
- Las líneas de documentos registrados leen la cabecera con una caché por documento (una lectura por documento, no por línea).
- Los campos de cabecera (`customerName`, `salespersonCode`, `orderStatus`, `orderDate` en ventas…) se muestran pero **no se pueden filtrar** con `$filter`; usa los campos propios de la línea (`postingDate`, `customerNo`, `shipmentDate`…).
- El nombre del producto en las líneas es la descripción de la propia línea. La categoría de producto solo está en `itemSales`, `itemPurchases`, `inventoryStock` y `productionMovements`.
- `Posting Date` no existe en las líneas de pedido: usa `shipmentDate` (ventas) y `orderDate` / `expectedReceiptDate` (compras).

### Pendiente de verificar con datos reales

Estas APIs se han compilado pero **aún no se han ejecutado contra un entorno de BC con datos**. Los JSON de ejemplo son ficticios. Antes de dar por buenas las cifras:

- Comprobar con una llamada qué devuelve exactamente `status` de eventos y `eventStatus` (nombre del valor `EnProceso` o el texto "En proceso").
- Verificar que los registros **sin línea de negocio** siguen apareciendo en las queries (`businessLineCode = ""`) y que el número de filas no cambia respecto a antes de añadir LINEA (ver las llamadas de comprobación en [dashboard-api.http](./dashboard-api.http)).
- Comprobar que `$filter` sobre `businessLineName` funciona en las queries.
- `recipes` filtra por un campo calculado (`Assembly BOM`); si es lento con muchos productos, avisar.
- `eventReceivables` solo incluye facturas ligadas a un evento (no abonos); `salesLcy` y `remainingAmountInclVatLcy` deben cuadrar con `salesEntries` para esas facturas.
- Contrastar un mes cerrado: totales de `salesEntries` y `purchaseEntries` frente a la contabilidad.
