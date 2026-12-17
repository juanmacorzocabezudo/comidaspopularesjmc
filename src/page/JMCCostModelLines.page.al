page 53124 "JMC Cost Model Lines"
{
    Caption = 'Products', Comment = 'ESP="Productos"';
    PageType = ListPart;
    SourceTable = "JMC Cost Model Line";
    SourceTableView = sorting("JMC Model Code", "JMC Item No.", "JMC Unit of Measure Code", "JMC Allocation Method");
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("JMC Item No."; Rec."JMC Item No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Identifies the product for this row. The model has one row per product, in its base unit.', Comment = 'ESP="Identifica el producto de esta línea. El modelo tiene una línea por producto, en su unidad base."';
                }
                field("JMC Item Description"; Rec."JMC Item Description")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the product name saved in the model. It helps identify the row and does not change how expenses are distributed.', Comment = 'ESP="Muestra el nombre del producto guardado en el modelo. Sirve para identificar la línea y no cambia cómo se reparten los gastos."';
                }
                field("JMC Cost Value Type"; Rec."JMC Cost Value Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the cost type used by the model. Calculated product costs are always amounts in euros; recipe percentages are converted using the saved recipe cost.', Comment = 'ESP="Muestra el tipo de coste utilizado por el modelo. Los costes calculados por producto siempre son importes en euros; los porcentajes de la receta se convierten usando el coste de receta guardado."';
                }
                field("JMC Total Cost"; Rec."JMC Total Cost")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the calculated industrial, full management and personnel costs, without recipe cost, in euros per row unit. Compare it with Final Manual Cost.', Comment = 'ESP="Muestra los costes industrial, completo de gestión y de personal, sin coste de receta, en euros por unidad de la línea. Compárelo con Coste final manual."';
                }
                field("JMC Final Cost"; Rec."JMC Final Cost")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the manual structure cost. Calculate All Costs reads C01 from the recipe; Recalculate Costs keeps the manual value. Use the CA or PT apply action to update the recipe.', Comment = 'ESP="Muestra el coste manual de estructura. Calcular todos los costes lee C01 de la receta; Recalcular costes conserva el valor manual. Use la acción de aplicar CA o PT para actualizar la receta."';
                    Editable = Rec."JMC Manual Totals Ready" and Rec."JMC Structure Totals Ready";
                    Style = Ambiguous;
                    StyleExpr = true;

                    trigger OnValidate()
                    begin
                        CurrPage.SaveRecord();
                        CurrPage.Update(false);
                    end;
                }
                field("JMC Cost Difference"; Rec."JMC Cost Difference")
                {
                    ApplicationArea = All;
                    Caption = 'Cost Difference', Comment = 'ESP="Diferencia coste"';
                    Style = Unfavorable;
                    StyleExpr = Rec."JMC Cost Difference" < 0;
                }
                field("JMC Actual Production Qty."; Rec."JMC Actual Production Qty.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows net production in the period in the product base unit.', Comment = 'ESP="Muestra la fabricación del periodo en la unidad base del producto."';
                }
                field("JMC Theoretical Production Qty."; Rec."JMC Theoretical Production Qty.")
                {
                    ApplicationArea = All;
                    Editable = Rec."JMC Production Inputs Ready";
                    Style = Ambiguous;
                    StyleExpr = true;
                    ToolTip = 'Specifies the quantity in this line unit for Recalculate Costs. Initially it equals actual production. Zero excludes this line.', Comment = 'ESP="Especifica la cantidad en la unidad de esta línea para Recalcular costes. Inicialmente coincide con la fabricación real. Cero excluye esta línea."';
                }
                field("JMC Allocation Eligible"; Rec."JMC Allocation Eligible")
                {
                    ApplicationArea = All;
                    ToolTip = 'A check mark means that this row met the conditions to receive expenses in the last calculation. If it is not checked then read Calculation Issue. A zero cost on an ineligible row is not a valid calculated cost.', Comment = 'ESP="La marca indica que esta línea cumplió las condiciones para recibir gastos en el último cálculo. Si no está marcada consulte Incidencia del cálculo. Un coste a cero en una línea no apta no es un coste calculado válido."';
                }
                field("JMC Calculation Issue"; Rec."JMC Calculation Issue")
                {
                    ApplicationArea = All;
                    ToolTip = 'Explains why this product and unit could not receive an allocation. Correct the quantity and recalculate costs, or calculate all costs again to refresh the source data.', Comment = 'ESP="Explica por qué este producto y unidad no han podido recibir reparto. Corrija la cantidad y recalcule costes, o calcule todos los costes para actualizar los datos de origen."';
                    Style = Attention;
                    StyleExpr = Rec."JMC Calculation Issue" <> '';
                }
                field("JMC Recipe BOM Cost"; Rec."JMC Recipe BOM Cost")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the recipe EXWORK standard read when the model was calculated and expressed per row unit. It is used to convert recipe C01 percentages to amounts. It is hidden by default and is not part of the structure totals.', Comment = 'ESP="Muestra el EXWORK estándar de la receta leído al calcular el modelo y expresado por unidad de la línea. Se usa para convertir los porcentajes C01 de receta a importes. Está oculto de forma predeterminada y no forma parte de los totales de estructura."';
                    Visible = false;
                }
                field("JMC Unit of Measure Code"; Rec."JMC Unit of Measure Code")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Shows the product base unit used for quantities and unit costs.', Comment = 'ESP="Muestra la unidad base del producto utilizada para las cantidades y los costes unitarios."';
                }
                field("JMC Industrial Cost"; Rec."JMC Industrial Cost")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the industrial amount assigned to this row divided by its production quantity used in the calculation.', Comment = 'ESP="Muestra el importe industrial asignado a esta línea dividido entre la cantidad de fabricación utilizada en el cálculo."';
                }
                field("JMC Industrial Cost Pct."; Rec."JMC Industrial Cost Pct.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows industrial cost as a percentage of recipe cost for the same unit. For example 10 percent means industrial cost is one tenth of recipe cost. It is only a comparison and is not an extra cost to add.', Comment = 'ESP="Muestra el coste industrial como porcentaje del coste de receta para la misma unidad. Por ejemplo un diez por ciento significa que el coste industrial es la décima parte del coste de receta. Es solo una comparación y no otro coste que deba sumar."';
                }
                field("JMC Management Cost"; Rec."JMC Management Cost")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the management amount assigned to this row divided by its production quantity used in the calculation.', Comment = 'ESP="Muestra el importe de gestión asignado a esta línea dividido entre la cantidad de fabricación utilizada en el cálculo."';
                }
                field("JMC Management Cost Pct."; Rec."JMC Management Cost Pct.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows management cost as a percentage of recipe cost for the same unit. For example 10 percent means management cost is one tenth of recipe cost. It is only a comparison and is not an extra cost to add.', Comment = 'ESP="Muestra el coste de gestión como porcentaje del coste de receta para la misma unidad. Por ejemplo un diez por ciento significa que el coste de gestión es la décima parte del coste de receta. Es solo una comparación y no otro coste que deba sumar."';
                }
                field("JMC Personnel Cost"; Rec."JMC Personnel Cost")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows fixed and direct personnel cost per unit, kept as a separate cost component and included in Total Cost and EXWORK Structure.', Comment = 'ESP="Muestra el coste fijo y directo de personal por unidad, como partida independiente incluida en Total coste y EXWORK estructura."';
                }
                field("JMC Personnel Cost Pct."; Rec."JMC Personnel Cost Pct.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows personnel cost as a percentage of recipe cost for the same unit.', Comment = 'ESP="Muestra el coste de personal como porcentaje del coste de receta para la misma unidad."';
                }
                field("JMC Net Sales Quantity"; Rec."JMC Net Sales Quantity")
                {
                    ApplicationArea = All;
                    Caption = 'Sales Quantity', Comment = 'ESP="Cantidad de venta"';
                    ToolTip = 'Shows net sales in the product base unit during the period, including all sales units and uninvoiced shipments.', Comment = 'ESP="Muestra las ventas del periodo en la unidad base del producto, incluidas todas las unidades de venta y los envíos pendientes de facturar."';
                }
                field("JMC Assigned Industrial Cost"; Rec."JMC Assigned Industrial Cost")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the total industrial expense assigned to this product and unit for the whole period. It is not a unit cost. These amounts can be added across the lines of the calculation.', Comment = 'ESP="Muestra el gasto industrial total asignado a este producto y unidad para todo el periodo. No es un coste unitario. Estos importes pueden sumarse entre las líneas del cálculo."';
                }
                field("JMC Assigned Management Cost"; Rec."JMC Assigned Management Cost")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the total management expense assigned to this product and unit for the whole period. It is not a unit cost. These amounts can be added across the lines of the calculation.', Comment = 'ESP="Muestra el gasto de gestión total asignado a este producto y unidad para todo el periodo. No es un coste unitario. Estos importes pueden sumarse entre las líneas del cálculo."';
                }
                field("JMC Assigned Personnel Cost"; Rec."JMC Assigned Personnel Cost")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the total fixed and direct personnel amount assigned to this product and unit for the whole period. It is a separate component included in Total Cost.', Comment = 'ESP="Muestra el importe total de personal fijo y directo asignado a este producto y unidad para todo el periodo. Es una partida independiente incluida en Total coste."';
                }
                field(JMCTotalAssignedAmount; Rec."JMC Assigned Industrial Cost" + Rec."JMC Assigned Management Cost" + Rec."JMC Assigned Personnel Cost")
                {
                    ApplicationArea = All;
                    Caption = 'Total Assigned Amount', Comment = 'ESP="Importe total asignado"';
                    ToolTip = 'Shows the sum of the industrial, management and personnel amounts assigned to this product for the period. It is not a unit cost.', Comment = 'ESP="Muestra la suma de los importes industrial, de gestión y de personal asignados a este producto durante el periodo. No es un coste unitario."';
                    DecimalPlaces = 2 : 2;
                    Editable = false;
                    Style = Strong;
                    StyleExpr = true;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(JMCFilterColumns)
            {
                Caption = 'Filter Columns', Comment = 'ESP="Filtrar columnas"';
                ToolTip = 'Combines filters on stored line fields, such as product, business, quantities and costs. Use expressions such as >0 or 10..100. The calculated Total Assigned Amount column is not a stored field. Filters only affect the displayed lines, not calculations or recipe application.', Comment = 'ESP="Combina filtros en campos guardados de las líneas, como producto, negocio, cantidades y costes. Use expresiones como >0 o 10..100. La columna calculada Importe total asignado no es un campo guardado. Los filtros solo afectan a las líneas mostradas, no a los cálculos ni a la aplicación a recetas."';
                ApplicationArea = All;
                Image = Filter;

                trigger OnAction()
                var
                    jmcFilters: FilterPageBuilder;
                    jmcFilterNameLbl: Label 'Product Lines', Comment = 'ESP="Líneas de productos"';
                begin
                    CurrPage.SaveRecord();
                    jmcFilters.PageCaption(jmcFilterNameLbl);
                    jmcFilters.AddTable(jmcFilterNameLbl, Database::"JMC Cost Model Line");
                    jmcFilters.AddField(jmcFilterNameLbl, Rec."JMC Item No.");
                    jmcFilters.AddField(jmcFilterNameLbl, Rec."JMC Item Description");
                    jmcFilters.AddField(jmcFilterNameLbl, Rec."JMC Business Line");
                    jmcFilters.AddField(jmcFilterNameLbl, Rec."JMC Total Cost");
                    jmcFilters.AddField(jmcFilterNameLbl, Rec."JMC Final Cost");
                    jmcFilters.AddField(jmcFilterNameLbl, Rec."JMC Cost Difference");
                    jmcFilters.AddField(jmcFilterNameLbl, Rec."JMC Actual Production Qty.");
                    jmcFilters.AddField(jmcFilterNameLbl, Rec."JMC Theoretical Production Qty.");
                    jmcFilters.AddField(jmcFilterNameLbl, Rec."JMC Allocation Eligible");
                    jmcFilters.SetView(jmcFilterNameLbl, Rec.GetView(false));
                    if jmcFilters.RunModal() then begin
                        Rec.SetView(jmcFilters.GetView(jmcFilterNameLbl, false));
                        CurrPage.Update(false);
                    end;
                end;
            }
            action(JMCClearColumnFilters)
            {
                Caption = 'Clear Column Filters', Comment = 'ESP="Quitar filtros de columnas"';
                ToolTip = 'Removes column filters while keeping the current model scope.', Comment = 'ESP="Quita los filtros de columnas y mantiene el ámbito del modelo actual."';
                ApplicationArea = All;
                Image = ClearFilter;

                trigger OnAction()
                begin
                    CurrPage.SaveRecord();
                    Rec.SetView('');
                    Rec.SetCurrentKey("JMC Model Code", "JMC Item No.", "JMC Unit of Measure Code", "JMC Allocation Method");
                    CurrPage.Update(false);
                end;
            }
            action(JMCC01CostHistory)
            {
                Caption = 'Structure Cost History', Comment = 'ESP="Histórico costes de estructura"';
                ToolTip = 'Shows the C01 costs applied to the selected product and allows you to fix a historical value.', Comment = 'ESP="Muestra los costes C01 aplicados al producto seleccionado y permite fijar un valor histórico."';
                ApplicationArea = All;
                Image = History;
                RunObject = page "JMC C01 Cost History";
                RunPageLink = "JMC Item No." = field("JMC Item No.");
            }
            action(JMCRecalculateCosts)
            {
                Caption = 'Recalculate Costs', Comment = 'ESP="Recalcular costes"';
                ToolTip = 'Redistributes the saved costs using the theoretical production quantities without rereading accounting, production or recipes.', Comment = 'ESP="Redistribuye los costes guardados usando las cantidades teóricas de fabricación sin volver a leer contabilidad, producción ni recetas."';
                ApplicationArea = All;
                Image = Calculate;

                trigger OnAction()
                var
                    jmcCalculation: Codeunit "JMC Cost Model Calculation";
                    jmcModel: Record "JMC Cost Model";
                    jmcLine: Record "JMC Cost Model Line";
                    jmcModelCode: Code[20];
                    jmcCompletedLbl: Label 'Costs recalculated using the theoretical production quantities.', Comment = 'ESP="Costes recalculados con las cantidades teóricas de fabricación."';
                    jmcPartialLbl: Label 'Costs recalculated. Lines with issues: %1. Unallocated personnel cost: %2. Review the issues and unallocated accounting costs in the model. Personnel cost remains unallocated when a business has no eligible production quantity.', Comment = 'ESP="Costes recalculados. Líneas con incidencia: %1. Coste de personal sin repartir: %2. Revise las incidencias y los costes contables pendientes en el modelo. El coste de personal queda sin repartir cuando un negocio no tiene cantidad de fabricación apta."';
                begin
                    CurrPage.SaveRecord();
                    jmcModelCode := GetModelCode();
                    jmcCalculation.RecalculateProduction(jmcModelCode);
                    jmcModel.Get(jmcModelCode);
                    jmcLine.SetRange("JMC Model Code", jmcModelCode);
                    jmcLine.SetFilter("JMC Calculation Issue", '<>%1', '');
                    if (not jmcLine.IsEmpty()) or (jmcModel."JMC Sales Pending Industrial" <> 0) or (jmcModel."JMC Sales Pending Management" <> 0) or (jmcModel."JMC Resource Cost Pending" <> 0) then
                        Message(jmcPartialLbl, jmcLine.Count(), jmcModel."JMC Resource Cost Pending")
                    else
                        Message(jmcCompletedLbl);
                    CurrPage.Update(false);
                end;
            }
            action(JMCApplyCACostToRecipe)
            {
                Caption = 'Apply Final Cost to Catering Recipes', Comment = 'ESP="Aplicar coste final a recetas de Catering"';
                ToolTip = 'Applies the final structure cost of eligible CATERING products to C01 in recipe version 0. Percentage values are converted to euro amounts and the C01 type is set to Amount. Unchanged values are not recorded in the history; ineligible lines are skipped.', Comment = 'ESP="Aplica el coste final de estructura al C01 de la versión 0 de receta de los productos aptos de CATERING. Los porcentajes se convierten a importes en euros y el tipo de C01 se establece como Importe. Los valores sin cambios no se guardan en el histórico; se omiten las líneas no aptas."';
                ApplicationArea = All;
                Image = Apply;

                trigger OnAction()
                begin
                    ApplyCostToBusiness(Enum::"JMC Business Line Filter"::Catering, 'CATERING');
                end;
            }
            action(JMCApplyPTCostToRecipe)
            {
                Caption = 'Apply Final Cost to Industry Recipes', Comment = 'ESP="Aplicar coste final a recetas de Alimentación"';
                ToolTip = 'Applies the final structure cost of eligible ALIMENTACION products to C01 in recipe version 0. Percentage values are converted to euro amounts and the C01 type is set to Amount. Unchanged values are not recorded in the history; ineligible lines are skipped.', Comment = 'ESP="Aplica el coste final de estructura al C01 de la versión 0 de receta de los productos aptos de ALIMENTACION. Los porcentajes se convierten a importes en euros y el tipo de C01 se establece como Importe. Los valores sin cambios no se guardan en el histórico; se omiten las líneas no aptas."';
                ApplicationArea = All;
                Image = Apply;

                trigger OnAction()
                begin
                    ApplyCostToBusiness(Enum::"JMC Business Line Filter"::Industry, 'ALIMENTACION');
                end;
            }
        }
    }

    local procedure GetModelCode(): Code[20]
    var
        jmcScope: Record "JMC Cost Model Line";
    begin
        jmcScope.Copy(Rec);
        jmcScope.FilterGroup(4);
        if jmcScope.GetFilter("JMC Model Code") <> '' then
            exit(jmcScope.GetRangeMin("JMC Model Code"));
        Rec.TestField("JMC Model Code");
        exit(Rec."JMC Model Code");
    end;

    local procedure ApplyCostToBusiness(jmcBusiness: Enum "JMC Business Line Filter"; jmcBusinessLabel: Text)
    var
        jmcCompanyInfo: Record "Company Information";
        jmcRecipeCosts: Codeunit "JMC Structure Recipe Costs";
        jmcChangedItems: List of [Text];
        jmcRecipients: Text;
        jmcNotificationError: Text;
        jmcApplied: Integer;
        jmcUnchanged: Integer;
        jmcSkipped: Integer;
        jmcConfirmLbl: Label 'Apply the final structure cost of all eligible %1 products in this model to C01 in their recipes? Percentage values will be converted to euro amounts and C01 will be set to Amount. Lines with calculation issues will be skipped.', Comment = 'ESP="¿Aplicar el coste final de estructura de todos los productos %1 aptos de este modelo a C01 en sus recetas? Los porcentajes se convertirán a importes en euros y C01 se establecerá como Importe. Se omitirán las líneas con incidencias de cálculo."';
        jmcAppliedLbl: Label 'Final cost applied to %1 recipes. Recipes with no change: %2. Lines skipped due to calculation issues: %3. No standard cost calculation or posting has been run.', Comment = 'ESP="Coste final aplicado a %1 recetas. Recetas sin cambios: %2. Líneas omitidas por incidencias de cálculo: %3. No se ha ejecutado ningún cálculo de coste estándar ni registro contable."';
        jmcEmailSentLbl: Label 'The cost notification email was sent.', Comment = 'ESP="Se ha enviado el email de notificación de costes."';
        jmcEmailFailedLbl: Label 'The cost changes were saved, but the notification email could not be confirmed. Do not apply the costs again just to resend the email. Details: %1', Comment = 'ESP="Los cambios de coste se han guardado, pero no se ha podido confirmar el email de notificación. No vuelva a aplicar los costes solo para reenviar el email. Detalles: %1"';
    begin
        CurrPage.SaveRecord();
        if not Confirm(jmcConfirmLbl, false, jmcBusinessLabel) then
            exit;
        if jmcCompanyInfo.Get() then
            case jmcBusiness of
                jmcBusiness::Catering:
                    jmcRecipients := jmcCompanyInfo."JMC CA Cost Email";
                jmcBusiness::Industry:
                    jmcRecipients := jmcCompanyInfo."JMC PT Cost Email";
            end;
        jmcRecipeCosts.ApplyModelForBusinessWithItems(GetModelCode(), jmcBusiness, jmcApplied, jmcUnchanged, jmcSkipped, jmcChangedItems);
        if (jmcRecipients <> '') and (jmcApplied > 0) then begin
            jmcRecipeCosts.SetNotification(jmcRecipients, jmcBusinessLabel, jmcChangedItems);
            Commit();
            if not jmcRecipeCosts.Run() then begin
                jmcNotificationError := GetLastErrorText();
                Message(jmcAppliedLbl, jmcApplied, jmcUnchanged, jmcSkipped);
                Message(jmcEmailFailedLbl, jmcNotificationError);
                exit;
            end;
            Message(jmcAppliedLbl, jmcApplied, jmcUnchanged, jmcSkipped);
            Message(jmcEmailSentLbl);
            exit;
        end;
        Message(jmcAppliedLbl, jmcApplied, jmcUnchanged, jmcSkipped);
    end;
}
