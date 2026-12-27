table 53103 "JMC Cost Model Line"
{
    Caption = 'Cost Model Line', Comment = 'ESP="Línea modelo de costes"';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "JMC Model Code"; Code[20])
        {
            Caption = 'Model Code', Comment = 'ESP="Código modelo"';
            TableRelation = "JMC Cost Model"."JMC Code";
        }
        field(2; "JMC Line No."; Integer)
        {
            Caption = 'Line No.', Comment = 'ESP="Nº línea"';
        }
        field(3; "JMC Allocation Method"; Enum "JMC Cost Allocation Method")
        {
            Caption = 'Allocation Method', Comment = 'ESP="Método de reparto"';
            ToolTip = 'Identifies the calculation of this line. The model only has the calculation against products.', Comment = 'ESP="Identifica el cálculo de esta línea. El modelo solo dispone del cálculo contra productos."';
        }
        field(4; "JMC Item No."; Code[20])
        {
            Caption = 'Item No.', Comment = 'ESP="Nº producto"';
            TableRelation = Item."No.";
            ToolTip = 'Specifies the item included in the cost model.', Comment = 'ESP="Especifica el producto incluido en el modelo de costes."';

            trigger OnValidate()
            var
                jmcItem: Record Item;
            begin
                if "JMC Item No." = '' then begin
                    Clear("JMC Item Description");
                    Clear("JMC Unit of Measure Code");
                end else begin
                    jmcItem.Get("JMC Item No.");
                    "JMC Item Description" := jmcItem.Description;
                    Validate("JMC Unit of Measure Code", jmcItem."Base Unit of Measure");
                end;
                "JMC Cost Value Type" := "JMC Cost Value Type"::Amount;
                RequireLineRecalculation();
            end;
        }
        field(5; "JMC Item Description"; Text[100])
        {
            Caption = 'Item Description', Comment = 'ESP="Producto"';
            Editable = false;
            ToolTip = 'Specifies the item description copied when the item is selected.', Comment = 'ESP="Especifica la descripción copiada al seleccionar el producto."';
        }
        field(6; "JMC Unit of Measure Code"; Code[10])
        {
            Caption = 'Unit of Measure Code', Comment = 'ESP="Unidad de medida"';
            TableRelation = "Item Unit of Measure".Code where("Item No." = field("JMC Item No."));
            ToolTip = 'Shows the product base unit used for this line when all costs are calculated.', Comment = 'ESP="Muestra la unidad base del producto utilizada en esta línea al calcular todos los costes."';

            trigger OnValidate()
            begin
                if "JMC Unit of Measure Code" <> xRec."JMC Unit of Measure Code" then
                    RequireLineRecalculation();
            end;
        }
        field(7; "JMC Recipe BOM Cost"; Decimal)
        {
            Caption = 'Recipe BOM Cost', Comment = 'ESP="Coste receta LM"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Shows the recipe EXWORK standard per line unit saved by Calculate All Costs. It is used to convert recipe C01 percentages to amounts and is not part of the structure totals.', Comment = 'ESP="Muestra el EXWORK estándar de la receta por unidad de línea guardado al calcular todos los costes. Se usa para convertir los porcentajes C01 de receta a importes y no forma parte de los totales de estructura."';

            trigger OnValidate()
            begin
                RecalculateCosts();
            end;
        }
        field(8; "JMC Cost Value Type"; Enum "JMC Cost Value Type")
        {
            Caption = 'Cost Type', Comment = 'ESP="Tipo coste"';
            Editable = false;
            InitValue = Amount;
            ToolTip = 'Shows the cost type used by the model. Calculated product costs are always amounts in euros; recipe percentages are converted using the saved recipe cost.', Comment = 'ESP="Muestra el tipo de coste utilizado por el modelo. Los costes calculados por producto siempre son importes en euros; los porcentajes de la receta se convierten usando el coste de receta guardado."';
        }
        field(9; "JMC Priority Level"; Integer)
        {
            Caption = 'Priority Level', Comment = 'ESP="Nivel de prioridad"';
            InitValue = 1;
            MinValue = 1;
            MaxValue = 5;
            Editable = false;
            ToolTip = 'Specifies the priority of the item, from 1 to 5, copied from the item card when the model is calculated. It cannot be edited here; change it on the item card.', Comment = 'ESP="Especifica la prioridad del producto, del 1 al 5, copiada de la ficha del producto al calcular el modelo. No se puede editar aquí; cámbiela en la ficha del producto."';

            trigger OnValidate()
            begin
                if ("JMC Priority Level" < 1) or ("JMC Priority Level" > 5) then
                    FieldError("JMC Priority Level");
            end;
        }
        field(10; "JMC Industrial Cost"; Decimal)
        {
            Caption = 'Industrial Cost', Comment = 'ESP="Coste industrial"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Specifies the original calculated industrial cost per selected unit, before final manual adjustments.', Comment = 'ESP="Especifica el coste industrial calculado original por unidad seleccionada, antes de los ajustes manuales finales."';

            trigger OnValidate()
            begin
                RecalculateCosts();
            end;
        }
        field(11; "JMC Industrial Cost Pct."; Decimal)
        {
            Caption = 'Industrial Cost %', Comment = 'ESP="% CI"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Specifies the original calculated industrial cost as a percentage of recipe cost.', Comment = 'ESP="Especifica el coste industrial calculado original como porcentaje del coste de receta."';

            trigger OnValidate()
            begin
                RecalculateCosts();
            end;
        }
        field(12; "JMC Management Cost"; Decimal)
        {
            Caption = 'Full Management Cost', Comment = 'ESP="Coste completo de gestión"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Specifies the original calculated additional management cost per selected unit, before final manual adjustments.', Comment = 'ESP="Especifica el coste de gestión adicional calculado original por unidad seleccionada, antes de los ajustes manuales finales."';

            trigger OnValidate()
            begin
                RecalculateCosts();
            end;
        }
        field(13; "JMC Management Cost Pct."; Decimal)
        {
            Caption = 'Management Cost %', Comment = 'ESP="% CG"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Specifies the original calculated additional management cost as a percentage of recipe cost.', Comment = 'ESP="Especifica el coste de gestión adicional calculado original como porcentaje del coste de receta."';

            trigger OnValidate()
            begin
                RecalculateCosts();
            end;
        }
        field(14; "JMC EXWORK Standard"; Decimal)
        {
            Caption = 'EXWORK Structure', Comment = 'ESP="EXWORK estructura"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Shows the sum of industrial, full management and personnel costs calculated per row unit, without recipe cost. It does not use Final Manual Cost and does not update the standard cost on the product card.', Comment = 'ESP="Muestra la suma de costes industrial, completo de gestión y de personal calculados por unidad de la línea, sin incluir el coste de receta. No utiliza Coste final manual ni actualiza el coste estándar de la ficha del producto."';
        }
        field(20; "JMC Net Sales Quantity"; Decimal)
        {
            Caption = 'Calculated Net Sales Quantity', Comment = 'ESP="Cantidad de venta calculada"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Shows net sales across all presentations in the product base unit. Returns subtract and uninvoiced shipments are included.', Comment = 'ESP="Muestra las ventas de todas las presentaciones en la unidad base del producto. Las devoluciones restan y se incluyen envíos sin facturar."';
        }
        field(21; "JMC Applied Priority Factor"; Decimal)
        {
            Caption = 'Applied Priority Factor', Comment = 'ESP="Factor de prioridad aplicado"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(22; "JMC Assigned Industrial Cost"; Decimal)
        {
            Caption = 'Assigned Industrial Amount', Comment = 'ESP="Importe industrial asignado"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Specifies the allocation for this product in the calculation against products.', Comment = 'ESP="Especifica el reparto de este producto en el cálculo contra productos."';
        }
        field(23; "JMC Assigned Management Cost"; Decimal)
        {
            Caption = 'Assigned Management Amount', Comment = 'ESP="Importe de gestión asignado"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(24; "JMC Calculation Issue"; Text[250])
        {
            Caption = 'Calculation Issue', Comment = 'ESP="Incidencia del cálculo"';
            Editable = false;
            ToolTip = 'Explains why no allocation was calculated. Zero structure amounts on a line with an issue are not a valid zero cost.', Comment = 'ESP="Explica por qué no se ha calculado el reparto. Los importes de estructura a cero en una línea con incidencia no representan un coste cero válido."';
        }
        field(25; "JMC Allocation Eligible"; Boolean)
        {
            Caption = 'Eligible for Allocation', Comment = 'ESP="Apto para reparto"';
            Editable = false;
        }
        field(26; "JMC Net Sales Base Qty."; Decimal)
        {
            Caption = 'Net Sales Quantity (Base)', Comment = 'ESP="Cantidad de venta (base)"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Shows net sales across all presentations in the product base unit. This is the same quantity as Calculated Net Sales Quantity.', Comment = 'ESP="Muestra las ventas de todas las presentaciones en la unidad base del producto. Es la misma cantidad que Cantidad de venta calculada."';
        }
        field(28; "JMC Total Cost"; Decimal)
        {
            Caption = 'Total Cost', Comment = 'ESP="Total coste"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Specifies calculated industrial, full management and personnel costs, excluding recipe cost, in euros per line unit.', Comment = 'ESP="Especifica los costes industrial, completo de gestión y de personal calculados, sin incluir la receta, en euros por unidad de la línea."';
        }
        field(30; "JMC Final Cost"; Decimal)
        {
            Caption = 'Final Manual Cost', Comment = 'ESP="Coste final manual"';
            DecimalPlaces = 2 : 2;
            MinValue = 0;
            ToolTip = 'Specifies the structure cost retained for this line. Calculate All Costs reads C01 from the recipe. Transfer Costs replaces this value with Total Cost. Use the CA or PT apply action to update the recipe.', Comment = 'ESP="Especifica el coste de estructura que se mantiene para esta línea. Calcular todos los costes lee C01 de la receta. Traspasar costes sustituye este valor por Total coste. Use la acción de aplicar CA o PT para actualizar la receta."';

            trigger OnValidate()
            begin
                if "JMC Final Cost" < 0 then
                    FieldError("JMC Final Cost");
                "JMC Final Cost" := Round("JMC Final Cost", 0.01);
                RecalculateCostDifference();
            end;
        }
        field(33; "JMC Cost Difference"; Decimal)
        {
            Caption = 'Cost Difference', Comment = 'ESP="Diferencia de coste"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Shows Final Manual Cost minus Total Cost in euros per line unit. A negative value means the manual cost is lower than the calculated cost.', Comment = 'ESP="Muestra Coste final manual menos Total coste en euros por unidad de la línea. Un valor negativo indica que el coste manual es menor que el coste calculado."';
        }
        field(31; "JMC Manual Totals Ready"; Boolean)
        {
            Caption = 'Manual Totals Initialized', Comment = 'ESP="Totales manuales inicializados"';
            Editable = false;
        }
        field(32; "JMC Structure Totals Ready"; Boolean)
        {
            Caption = 'Structure-only Totals Initialized', Comment = 'ESP="Totales sin receta inicializados"';
            Editable = false;
        }
        field(34; "JMC Actual Production Qty."; Decimal)
        {
            Caption = 'Actual Production Quantity', Comment = 'ESP="Cantidad de fabricación"';
            DataClassification = CustomerContent;
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(35; "JMC Theoretical Production Qty."; Decimal)
        {
            Caption = 'Theoretical Production Quantity', Comment = 'ESP="Cantidad teórica fabricación"';
            DataClassification = CustomerContent;
            DecimalPlaces = 2 : 2;
            MinValue = 0;
            Editable = false;
        }
        field(36; "JMC Production Unit Factor"; Decimal)
        {
            Caption = 'Production Unit Factor', Comment = 'ESP="Factor de unidad de fabricación"';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(37; "JMC Source Calculation Issue"; Text[250])
        {
            Caption = 'Source Calculation Issue', Comment = 'ESP="Incidencia del cálculo de origen"';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(38; "JMC Production Inputs Ready"; Boolean)
        {
            Caption = 'Production Inputs Ready', Comment = 'ESP="Datos de fabricación preparados"';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(39; "JMC Personnel Cost"; Decimal)
        {
            Caption = 'Personnel Cost', Comment = 'ESP="Coste de personal"';
            DataClassification = CustomerContent;
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Shows fixed personnel structure cost per unit allocated to this product line. Direct personnel is not added.', Comment = 'ESP="Muestra el coste de estructura de personal fijo por unidad asignado a esta línea de producto. No se añade el personal directo."';
        }
        field(40; "JMC Personnel Cost Pct."; Decimal)
        {
            Caption = 'Personnel Cost %', Comment = 'ESP="% coste de personal"';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 2;
            Editable = false;
            ToolTip = 'Shows personnel cost as a percentage of the recipe cost for the same unit.', Comment = 'ESP="Muestra el coste de personal como porcentaje del coste de receta para la misma unidad."';
        }
        field(41; "JMC Assigned Personnel Cost"; Decimal)
        {
            Caption = 'Assigned Personnel Amount', Comment = 'ESP="Importe de personal asignado"';
            DataClassification = CustomerContent;
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Shows the fixed personnel structure amount allocated to this product and unit for the whole period, excluding direct personnel.', Comment = 'ESP="Muestra el importe de estructura de personal fijo asignado a este producto y unidad para todo el periodo, excluyendo el personal directo."';
        }
        field(42; "JMC Business Line"; Code[20])
        {
            Caption = 'Business Line', Comment = 'ESP="Línea de negocio"';
            DataClassification = CustomerContent;
            Editable = false;
            ToolTip = 'Stores the business determined by the parent item prefix when all costs are calculated.', Comment = 'ESP="Guarda el negocio determinado por el prefijo del producto principal al calcular todos los costes."';
        }
        field(43; "JMC Actual Production Cost Base"; Decimal)
        {
            Caption = 'Net Assembly Cost Base', Comment = 'ESP="Base de coste neto de ensamblado"';
            DataClassification = CustomerContent;
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Stores posted assembly line costs for this parent item, including machine resources but excluding person resources. Negative totals per item are treated as zero.', Comment = 'ESP="Guarda los costes de las líneas de ensamblados registrados de este producto principal, incluidos los recursos de tipo máquina pero excluidos los recursos de tipo persona. Los totales negativos por producto se consideran cero."';
        }
        field(44; "JMC Direct Assembly Personnel"; Decimal)
        {
            Caption = 'Direct Assembly Personnel Amount', Comment = 'ESP="Importe directo de personal de ensamblado"';
            DataClassification = CustomerContent;
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Stores direct assembly personnel for reference only. This amount is not added to Total Cost or allocated structure.', Comment = 'ESP="Guarda el personal directo de ensamblados solo como referencia. Este importe no se suma a Total coste ni a la estructura repartida."';
        }
        field(45; "JMC Recipe C01 Cost Type"; Enum "JMC Cost Value Type")
        {
            Caption = 'Recipe C01 Cost Type Snapshot', Comment = 'ESP="Tipo de coste C01 de receta guardado"';
            DataClassification = CustomerContent;
            Editable = false;
            ToolTip = 'Stores the recipe C01 cost type used by the calculation. It is updated when the calculated amount is applied to the recipe.', Comment = 'ESP="Guarda el tipo de coste C01 de receta utilizado en el cálculo. Se actualiza al aplicar el importe calculado a la receta."';
        }
    }

    keys
    {
        key(PK; "JMC Model Code", "JMC Line No.")
        {
            Clustered = true;
        }
        key(ItemMethod; "JMC Model Code", "JMC Item No.", "JMC Unit of Measure Code", "JMC Allocation Method")
        {
            Unique = true;
        }
    }

    trigger OnInsert()
    var
        jmcCostModelLine: Record "JMC Cost Model Line";
    begin
        TestField("JMC Model Code");
        TestField("JMC Item No.");
        if "JMC Line No." = 0 then begin
            jmcCostModelLine.LockTable();
            jmcCostModelLine.SetRange("JMC Model Code", "JMC Model Code");
            if jmcCostModelLine.FindLast() then
                "JMC Line No." := jmcCostModelLine."JMC Line No.";
            "JMC Line No." += 10000;
        end;
        RecalculateCosts();
        InvalidateCalculation("JMC Model Code");
    end;

    trigger OnModify()
    begin
        if ("JMC Industrial Cost" <> xRec."JMC Industrial Cost") or
           ("JMC Management Cost" <> xRec."JMC Management Cost") or
           ("JMC Personnel Cost" <> xRec."JMC Personnel Cost") or
           ("JMC Recipe BOM Cost" <> xRec."JMC Recipe BOM Cost") or
           ("JMC Cost Value Type" <> xRec."JMC Cost Value Type") or
           ("JMC Direct Assembly Personnel" <> xRec."JMC Direct Assembly Personnel")
        then
            RecalculateCosts()
        else
            RecalculateCostDifference();
        Validate("JMC Final Cost");
        InvalidateCalculation("JMC Model Code");
    end;

    trigger OnDelete()
    begin
        InvalidateCalculation("JMC Model Code");
    end;

    trigger OnRename()
    begin
        InvalidateCalculation(xRec."JMC Model Code");
        InvalidateCalculation("JMC Model Code");
    end;

    local procedure InvalidateCalculation(jmcModelCode: Code[20])
    var
        jmcCostModel: Record "JMC Cost Model";
    begin
        if jmcCostModel.Get(jmcModelCode) then
            if jmcCostModel."JMC Calculation Current" then begin
                jmcCostModel."JMC Calculation Current" := false;
                jmcCostModel.Modify(false);
            end;
    end;

    procedure RecalculateCosts()
    var
        jmcRecipeCostRequiredErr: Label 'Enter a nonzero recipe cost before entering industrial, management or personnel amounts, so their percentages can be calculated.', Comment = 'ESP="Introduzca un coste de receta distinto de cero antes de introducir importes industriales, de gestión o de personal para poder calcular sus porcentajes."';
    begin
        if "JMC Recipe BOM Cost" = 0 then begin
            if ("JMC Industrial Cost" <> 0) or ("JMC Management Cost" <> 0) or
               ("JMC Personnel Cost" <> 0)
            then
                Error(jmcRecipeCostRequiredErr);
            "JMC Industrial Cost Pct." := 0;
            "JMC Management Cost Pct." := 0;
            "JMC Personnel Cost Pct." := 0;
        end else begin
            "JMC Industrial Cost Pct." := "JMC Industrial Cost" / "JMC Recipe BOM Cost" * 100;
            "JMC Management Cost Pct." := "JMC Management Cost" / "JMC Recipe BOM Cost" * 100;
            "JMC Personnel Cost Pct." := "JMC Personnel Cost" / "JMC Recipe BOM Cost" * 100;
        end;
        if "JMC Cost Value Type" = "JMC Cost Value Type"::Percentage then
            "JMC Total Cost" := "JMC Industrial Cost Pct." + "JMC Management Cost Pct." + "JMC Personnel Cost Pct."
        else
            "JMC Total Cost" := Round("JMC Industrial Cost" + "JMC Management Cost" + "JMC Personnel Cost", 0.01);
        "JMC EXWORK Standard" := Round("JMC Industrial Cost" + "JMC Management Cost" + "JMC Personnel Cost", 0.01);
        RecalculateCostDifference();
    end;

    procedure RecalculateCostDifference()
    begin
        "JMC Cost Difference" := Round("JMC Final Cost" - "JMC Total Cost", 0.01);
    end;

    procedure ResetFinalTotals()
    begin
        RecalculateCosts();
        "JMC Manual Totals Ready" := "JMC Allocation Eligible" and ("JMC Calculation Issue" = '');
        "JMC Structure Totals Ready" := "JMC Manual Totals Ready";
    end;

    local procedure RequireLineRecalculation()
    var
        jmcChangedLbl: Label 'Recalculate the model after changing the item or unit.', Comment = 'ESP="Recalcule el modelo tras cambiar el producto o la unidad."';
    begin
        "JMC Manual Totals Ready" := false;
        "JMC Structure Totals Ready" := false;
        RecalculateCostDifference();
        "JMC Allocation Eligible" := false;
        "JMC Calculation Issue" := jmcChangedLbl;
        "JMC Production Inputs Ready" := false;
    end;

    procedure TestManualTotals()
    var
        jmcModel: Record "JMC Cost Model";
        jmcDetail: Codeunit "JMC Cost Calculation Detail";
        jmcRecalculateErr: Label 'Calculate this model again before editing, simulating or applying final totals for this line. The line must be eligible and have no calculation issue.', Comment = 'ESP="Calcule de nuevo este modelo antes de editar, simular o aplicar los totales finales de esta línea. Debe ser apta y no tener incidencias."';
    begin
        jmcModel.Get("JMC Model Code");
        if not jmcModel."JMC Personnel Sources Ready" or not jmcDetail.HasCentPrecision("JMC Model Code") or
           not jmcDetail.HasPersonnelStructureTotals("JMC Model Code") or
           not jmcDetail.HasPayrollAccountExclusion("JMC Model Code")
        then
            Error(jmcRecalculateErr);
        if not "JMC Manual Totals Ready" or not "JMC Structure Totals Ready" or not "JMC Allocation Eligible" or ("JMC Calculation Issue" <> '') then
            Error(jmcRecalculateErr);
        TestField("JMC Recipe BOM Cost");
        if "JMC Final Cost" < 0 then
            FieldError("JMC Final Cost");
    end;

    procedure GetFinalExpenseAmount(): Decimal
    begin
        TestManualTotals();
        // Euros per line unit; a percentage is applied to the saved recipe cost of the same unit.
        if "JMC Cost Value Type" = "JMC Cost Value Type"::Percentage then
            exit(Round("JMC Final Cost" * "JMC Recipe BOM Cost" / 100, 0.01));
        exit(Round("JMC Final Cost", 0.01));
    end;
}
