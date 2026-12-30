# API Dashboard – CP-JMC Base

APIs OData v4 de **solo lectura** que alimentan el dashboard de dirección (ventas, compras, ensamblado y eventos). Los datos se introducen en Business Central; el dashboard solo consulta.

- **Publisher / grupo / versión:** `juanMariaCorzo` / `dashboard` / `v1.0`
- **URL base:** `https://api.businesscentral.dynamics.com/v2.0/{tenant}/{entorno}/api/juanMariaCorzo/dashboard/v1.0/companies({companyId})/{endpoint}`
- **Autenticación:** OAuth2 con una aplicación de Microsoft Entra registrada en BC. Asignarle el permission set **`JMC DASHBOARD READ`** (id 53181), de solo lectura.
- **Ejemplos de llamada:** [dashboard-api.http](./dashboard-api.http)

## Convenciones generales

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

### Cómo usar cada fuente de totales

- **Totales de ventas y de compras:** `salesEntries` y `purchaseEntries` (movimientos de cliente/proveedor). Incluyen servicios, recursos y cuentas contables.
- **Margen y coste real por producto:** `itemSales` e `itemPurchases`. Solo recogen productos, así que **no tienen por qué cuadrar** con los movimientos de cliente/proveedor.
- **Detalle por línea:** endpoints `…Lines`.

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

## Notas técnicas

- Todos los endpoints tienen `DataAccessIntent = ReadOnly` y solo admiten `GET`.
- Las líneas de documentos registrados leen la cabecera con una caché por documento (una lectura por documento, no por línea).
- Los campos de cabecera (`customerName`, `salespersonCode`, `orderStatus`, `orderDate` en ventas…) se muestran pero **no se pueden filtrar** con `$filter`; usa los campos propios de la línea (`postingDate`, `customerNo`, `shipmentDate`…).
- El nombre del producto en las líneas es la descripción de la propia línea. La categoría de producto solo está en `itemSales` e `itemPurchases`.
- `Posting Date` no existe en las líneas de pedido: usa `shipmentDate` (ventas) y `orderDate` / `expectedReceiptDate` (compras).
