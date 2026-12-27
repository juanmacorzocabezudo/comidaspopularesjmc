table 53105 "JMC Cost Calculation Detail"
{
    Caption = 'Saved Cost Calculation Detail', Comment = 'ESP="Detalle guardado del cálculo de costes"';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "JMC Model Code"; Code[20])
        {
            Caption = 'Breakdown Model Code', Comment = 'ESP="Código modelo del desglose"';
            TableRelation = "JMC Cost Model"."JMC Code";
        }
        field(2; "JMC Entry No."; Integer)
        {
            Caption = 'Detail Entry No.', Comment = 'ESP="Nº movimiento del detalle"';
        }
        field(3; "JMC Summary Field No."; Integer)
        {
            Caption = 'Summary Field No.', Comment = 'ESP="Nº campo del resumen"';
        }
        field(4; "JMC Detail Type"; Option)
        {
            Caption = 'Breakdown Level', Comment = 'ESP="Nivel del desglose"';
            ToolTip = 'Identifies what this row explains: an accounting, production or resource movement, a business cost, a unit group, a product allocation or money left unallocated. These are different steps, not amounts to add together.', Comment = 'ESP="Indica qué explica esta fila: un movimiento contable, de producción o de recursos, el coste de un negocio, un grupo de unidades, el reparto a un producto o dinero pendiente. Son pasos distintos, no importes que deban sumarse entre sí."';
            OptionMembers = Formula,Accounting,Production,Allocation,Pending,"Unit Group","Business Fund",Resource,"Resource Fund","Resource Allocation","Resource Pending",Cronus;
            OptionCaption = 'Formula,Accounting,Production,Allocation,Pending,Unit Group,Business Cost,Resource,Personnel Cost,Resource Allocation,Resource Pending,Cronus', Comment = 'ESP="Fórmula,Contabilidad,Producción,Reparto,Pendiente,Grupo de unidad,Coste del negocio,Recurso,Coste de personal,Reparto de recursos,Recursos pendientes,Cronus"';
        }
        field(5; "JMC Source Entry No."; Integer)
        {
            Caption = 'Source Entry or Line No.', Comment = 'ESP="Nº movimiento o línea de origen"';
            ToolTip = 'Shows the source movement number for accounting, production and resource rows, or the model line number for product allocations. It is not a document number. A zero means no source number applies.', Comment = 'ESP="Es el número del movimiento en filas contables, de producción y de recursos, o el número de línea del modelo en repartos a productos. No es el número de documento. Un cero indica que no corresponde un número de origen."';
        }
        field(6; "JMC Posting Date"; Date)
        {
            Caption = 'Posting Date', Comment = 'ESP="Fecha registro"';
            ToolTip = 'Shows the posting date of the source movement when the calculation was saved. It is blank for rows that explain a distribution rather than a movement.', Comment = 'ESP="Es la fecha de registro del movimiento de origen que se guardó al calcular. Está vacía en las filas que explican un reparto y no un movimiento."';
        }
        field(7; "JMC Document No."; Code[20])
        {
            Caption = 'Document No.', Comment = 'ESP="Nº documento"';
            ToolTip = 'Shows the source document. For an intermediate deduction, this is the consuming assembly; the producing assembly is shown separately.', Comment = 'ESP="Muestra el documento de origen. En un descuento de intermedio es el ensamblado consumidor; el ensamblado fabricante se muestra por separado."';
        }
        field(8; "JMC Account No."; Code[20])
        {
            Caption = 'Account No.', Comment = 'ESP="Nº cuenta"';
            ToolTip = 'Identifies the G/L account from which this expense was taken. It applies to accounting rows, not to the subsequent product allocations.', Comment = 'ESP="Identifica la cuenta contable de la que se tomó este gasto. Se utiliza en las filas contables, no en los repartos posteriores a productos."';
        }
        field(9; "JMC Item No."; Code[20])
        {
            Caption = 'Item No.', Comment = 'ESP="Nº producto"';
            ToolTip = 'Identifies the product in the production movement or allocation line. It is blank for amounts that apply to a whole business or group rather than one product.', Comment = 'ESP="Identifica el producto del movimiento de producción o de la línea de reparto. Está vacío en importes que corresponden a todo un negocio o grupo y no a un producto concreto."';
        }
        field(10; "JMC Unit Code"; Code[10])
        {
            Caption = 'Movement or Sales Unit', Comment = 'ESP="Unidad de movimiento o venta"';
            ToolTip = 'Shows the unit recorded on the production movement or used for the sales allocation, such as kilograms or boxes. Check the quantity field help before adding quantities from different rows.', Comment = 'ESP="Es la unidad anotada en el movimiento de producción o utilizada en el reparto de ventas, como kilos o cajas. Consulte la ayuda del campo cantidad antes de sumar cantidades de distintas filas."';
        }
        field(11; "JMC Business"; Code[20])
        {
            Caption = 'Business Line', Comment = 'ESP="Línea de negocio"';
            ToolTip = 'Identifies the business saved for this row when calculated.', Comment = 'ESP="Indica el negocio guardado para esta fila al calcular."';
        }
        field(12; "JMC Classification"; Enum "JMC Cost Classification")
        {
            Caption = 'Cost Classification', Comment = 'ESP="Clasificación del coste"';
            ToolTip = 'Indicates whether the amount belongs to industrial or management costs. Each category is distributed separately. Production rows do not use this classification.', Comment = 'ESP="Indica si el importe corresponde a costes industriales o de gestión. Cada categoría se reparte por separado. Los movimientos de producción no utilizan esta clasificación."';
        }
        field(13; "JMC Method"; Enum "JMC Cost Allocation Method")
        {
            Caption = 'Saved Allocation Method', Comment = 'ESP="Método de reparto guardado"';
        }
        field(14; "JMC Description"; Text[100])
        {
            Caption = 'Source Description', Comment = 'ESP="Descripción de origen"';
            ToolTip = 'Shows the account and movement description, or the product description, copied when calculating. Later description changes do not change this saved text.', Comment = 'ESP="Muestra la descripción de la cuenta y del movimiento, o la del producto, copiada al calcular. Los cambios posteriores de descripción no modifican este texto guardado."';
        }
        field(15; "JMC Formula"; Text[100])
        {
            Caption = 'Calculation Formula', Comment = 'ESP="Fórmula de cálculo"';
            ToolTip = 'Shows the calculation used for this row. The letters refer to the A, B and C value columns on the same row. Source movements have no formula because their amounts are taken directly.', Comment = 'ESP="Muestra la operación utilizada para esta fila. Las letras corresponden a las columnas de valores A, B y C de esa misma fila. Los movimientos de origen no tienen fórmula porque se toma su importe directamente."';
        }
        field(16; "JMC Operand A"; Decimal)
        {
            Caption = 'Operand A', Comment = 'ESP="Operando A"';
            ToolTip = 'Shows the value marked A in this row formula. In product allocations it measures how much the product counts in the distribution; in unit groups it is the value of the group recipes.', Comment = 'ESP="Es el valor marcado como A en la fórmula de esta fila. En repartos a productos mide cuánto cuenta el producto al distribuir el dinero; en grupos de unidad es el valor de las recetas del grupo."';
            DecimalPlaces = 2 : 2;
        }
        field(17; "JMC Operand B"; Decimal)
        {
            Caption = 'Operand B', Comment = 'ESP="Operando B"';
            ToolTip = 'Shows the value marked B in this row formula. In product allocations it is the sum of the weights of the products participating together. It is used to calculate each share, not as an extra cost.', Comment = 'ESP="Es el valor marcado como B en la fórmula de esta fila. En repartos a productos es la suma de los pesos de los productos que participan juntos. Sirve para calcular cada parte, no es un coste adicional."';
            DecimalPlaces = 2 : 2;
        }
        field(18; "JMC Operand C"; Decimal)
        {
            Caption = 'Operand C', Comment = 'ESP="Operando C"';
            ToolTip = 'Shows the money to distribute in formulas that use C. For a product it is the amount available to its group or business; for a unit group it is the business amount. It is not an additional amount.', Comment = 'ESP="Es el dinero que se reparte en las fórmulas que utilizan C. Para un producto es el importe disponible para su grupo o negocio; para un grupo de unidad es el importe del negocio. No es un importe adicional."';
            DecimalPlaces = 2 : 2;
        }
        field(19; "JMC Raw Result"; Decimal)
        {
            Caption = 'Result before Rounding', Comment = 'ESP="Resultado antes de redondeo"';
            ToolTip = 'Shows this row result before rounding or adjusting the final remaining amount. The saved result can differ slightly so that all allocated amounts match the available amount.', Comment = 'ESP="Es el resultado de esta fila antes de redondear o ajustar el importe que queda al final. El resultado guardado puede variar ligeramente para que todo lo repartido coincida con el importe disponible."';
            DecimalPlaces = 2 : 2;
        }
        field(20; "JMC Result"; Decimal)
        {
            Caption = 'Result or Contribution', Comment = 'ESP="Resultado o aportación"';
            ToolTip = 'Shows how much this row contributes. In product allocations it is the money assigned to the product. Do not add different levels together, because that would count the same money more than once.', Comment = 'ESP="Muestra cuánto aporta esta fila. En repartos a productos es el dinero asignado al producto. No sume niveles distintos, porque contaría el mismo dinero más de una vez."';
            DecimalPlaces = 2 : 2;
        }
        field(21; "JMC Rounding Difference"; Decimal)
        {
            Caption = 'Rounding or Residual Difference', Comment = 'ESP="Diferencia de redondeo o residuo"';
            ToolTip = 'Shows this row saved result minus its result before rounding. It explains adjustments needed to distribute the amount exactly; it does not add another expense.', Comment = 'ESP="Es el resultado guardado de esta fila menos su resultado antes de redondear. Explica los ajustes necesarios para repartir exactamente el importe; no añade otro gasto."';
            DecimalPlaces = 2 : 2;
        }
        field(22; "JMC Source Amount"; Decimal)
        {
            Caption = 'Original Amount', Comment = 'ESP="Importe original"';
            ToolTip = 'Shows the original source amount. For an intermediate deduction it is the cost of the producing assembly, before applying the quantity proportion.', Comment = 'ESP="Muestra el importe original de la fuente. En un descuento de intermedio es el coste del ensamblado fabricante, antes de aplicar la proporción de cantidad."';
            DecimalPlaces = 2 : 2;
        }
        field(23; "JMC Included"; Boolean)
        {
            Caption = 'Included when Calculated', Comment = 'ESP="Incluido al calcular"';
            ToolTip = 'Indicates whether this row participated in the saved calculation. If not selected, check the exclusion reason. Included rows at different levels still describe steps of the same calculation and must not all be added together.', Comment = 'ESP="Indica si esta fila participó en el cálculo guardado. Si no está marcada, consulte el motivo de exclusión. Las filas incluidas de distintos niveles siguen siendo pasos del mismo cálculo y no deben sumarse todas."';
        }
        field(24; "JMC Issue"; Text[250])
        {
            Caption = 'Exclusion or Pending Reason', Comment = 'ESP="Motivo de exclusión o pendiente"';
            ToolTip = 'Explains why a movement or product was excluded, or why money could not be distributed. The reason is the one saved when calculating; correcting the source requires recalculating to update this detail.', Comment = 'ESP="Explica por qué se excluyó un movimiento o producto, o por qué no se pudo repartir un importe. Es el motivo guardado al calcular; si corrige el origen, debe recalcular para actualizar este detalle."';
        }
        field(25; "JMC Quantity"; Decimal)
        {
            Caption = 'Movement or Sales Quantity', Comment = 'ESP="Cantidad de movimiento o venta"';
            ToolTip = 'Shows the posted assembly base quantity, the component line quantity in its unit, or the production quantity used for an allocation. Do not add quantities with different units or purposes.', Comment = 'ESP="Muestra la cantidad base del ensamblado registrado, la cantidad de la línea de componente en su unidad o la cantidad de fabricación utilizada para un reparto. No sume cantidades con diferentes unidades o fines."';
            DecimalPlaces = 0 : 5;
        }
        field(26; "JMC Calculated At"; DateTime)
        {
            Caption = 'Breakdown Calculation Time', Comment = 'ESP="Fecha y hora del cálculo del desglose"';
        }
        field(27; "JMC Starting Date"; Date)
        {
            Caption = 'Breakdown Starting Date', Comment = 'ESP="Fecha inicial del desglose"';
        }
        field(28; "JMC Ending Date"; Date)
        {
            Caption = 'Breakdown Ending Date', Comment = 'ESP="Fecha final del desglose"';
        }
        field(29; "JMC Account Filter"; Text[250])
        {
            Caption = 'Saved Accounting Filter', Comment = 'ESP="Filtro contable guardado"';
        }
        field(30; "JMC Rounding Precision"; Decimal)
        {
            ObsoleteState = Pending;
            ObsoleteReason = 'Amounts are always rounded to 0.01, so no rounding precision is saved.';
            ObsoleteTag = '27.5.0.50';
            Caption = 'Saved Monetary Rounding Precision', Comment = 'ESP="Precisión de redondeo monetario guardada"';
            DecimalPlaces = 2 : 2;
        }
        field(31; "JMC Base Quantity"; Decimal)
        {
            Caption = 'Allocation Base', Comment = 'ESP="Base de reparto"';
            ToolTip = 'Shows the saved base used for this allocation. In the current structure allocation it is the product production cost excluding personnel; other allocation methods may use a different base.', Comment = 'ESP="Muestra la base guardada para este reparto. En el reparto actual de estructura es el coste de producción del producto sin personal; otros métodos pueden utilizar otra base."';
            DecimalPlaces = 2 : 2;
        }
        field(32; "JMC Base Recipe Cost"; Decimal)
        {
            Caption = 'Base Recipe Unit Cost', Comment = 'ESP="Coste receta por unidad base"';
            ToolTip = 'Shows the recipe cost used for one base unit of the product when calculating. It is not the selling price or the amount allocated to that product.', Comment = 'ESP="Es el coste de receta utilizado para una unidad base del producto al calcular. No es el precio de venta ni el importe de estructura asignado al producto."';
            DecimalPlaces = 2 : 2;
        }
        field(33; "JMC Priority Factor"; Decimal)
        {
            Caption = 'Saved Applied Priority Factor', Comment = 'ESP="Factor de prioridad aplicado guardado"';
            ToolTip = 'Shows the priority percentage applied to this line weight as a multiplier, for example 0.8 for 80 percent. A higher value gives it a larger relative share. This is the value saved when calculating, not necessarily the current setting.', Comment = 'ESP="Es el porcentaje de la prioridad aplicado al peso de esta línea como multiplicador, por ejemplo 0,8 para el 80 %. Un valor mayor le da una participación relativa mayor. Es el valor guardado al calcular y puede no coincidir con la configuración actual."';
            DecimalPlaces = 2 : 2;
        }
        field(34; "JMC Priority Level"; Integer)
        {
            Caption = 'Saved Item Priority Level', Comment = 'ESP="Nivel de prioridad del producto guardado"';
            ToolTip = 'Shows the priority from 1 to 5 that the item had on its card when calculating. It selects the percentage applied to the distribution. Changing the priority later does not change this saved breakdown.', Comment = 'ESP="Es la prioridad del 1 al 5 que tenía el producto en su ficha al calcular. Determina el porcentaje aplicado al reparto. Cambiar la prioridad después no modifica este desglose guardado."';
        }
        field(35; "JMC Resource No."; Code[20])
        {
            Caption = 'Resource No.', Comment = 'ESP="Nº recurso"';
            TableRelation = Resource."No.";
            ToolTip = 'Identifies the resource associated with the saved personnel expense.', Comment = 'ESP="Identifica el recurso asociado al gasto de personal guardado."';
        }
        field(36; "JMC Source Table ID"; Integer)
        {
            Caption = 'Source Table ID', Comment = 'ESP="ID tabla de origen"';
        }
        field(37; "JMC Effective Date"; Date)
        {
            Caption = 'Calculation Date', Comment = 'ESP="Fecha para el cálculo"';
            ToolTip = 'Shows the date used to select this source for the saved calculation. Catering assemblies use the earliest invoice service date for their event, or the event date if no service date is available. The posting date remains unchanged.', Comment = 'ESP="Muestra la fecha utilizada para seleccionar este origen en el cálculo guardado. Los ensamblados de Catering usan la primera fecha de servicio de factura del evento o la fecha del evento si no hay fecha de servicio. La fecha de registro no cambia."';
        }
        field(38; "JMC Source Item No."; Code[20])
        {
            Caption = 'Source Item No.', Comment = 'ESP="Nº producto de procedencia"';
            TableRelation = Item."No.";
            ToolTip = 'Shows the parent item of the posted assembly.', Comment = 'ESP="Muestra el producto principal del ensamblado registrado."';
        }
        field(39; "JMC Producer Document No."; Code[20])
        {
            Caption = 'Producing Assembly No.', Comment = 'ESP="Nº ensamblado fabricante"';
            TableRelation = "Posted Assembly Header"."No.";
            ToolTip = 'Shows the posted assembly whose cost is deducted from the consuming assembly.', Comment = 'ESP="Muestra el ensamblado registrado cuyo coste se descuenta del ensamblado consumidor."';
        }
        field(40; "JMC Producer Base Quantity"; Decimal)
        {
            Caption = 'Produced Base Quantity', Comment = 'ESP="Cantidad fabricada en unidad base"';
            DecimalPlaces = 0 : 5;
            ToolTip = 'Shows the producing assembly quantity in its base unit, used as the denominator of the deduction.', Comment = 'ESP="Muestra la cantidad del ensamblado fabricante en unidad base, utilizada como denominador del descuento."';
        }
        field(41; "JMC Application Entry No."; Integer)
        {
            Caption = 'Item Application Entry No.', Comment = 'ESP="Nº movimiento aplicación producto"';
            TableRelation = "Item Application Entry"."Entry No.";
            ToolTip = 'Identifies the item application used for the deduction.', Comment = 'ESP="Identifica la aplicación de producto utilizada para el descuento."';
        }
        field(42; "JMC Source Record ID"; RecordId)
        {
            Caption = 'Source Record ID', Comment = 'ESP="ID del registro de origen"';
        }
    }

    keys
    {
        key(PK; "JMC Model Code", "JMC Entry No.")
        {
            Clustered = true;
        }
        key(Summary; "JMC Model Code", "JMC Detail Type", "JMC Summary Field No.")
        {
        }
    }
}
