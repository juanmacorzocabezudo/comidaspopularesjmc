report 53111 "JMC Calculate Model Costs"
{
    Caption = 'Calculate All Costs', Comment = 'ESP="Calcular todos los costes"';
    ProcessingOnly = true;
    UseRequestPage = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Calculation for Model Review Only', Comment = 'ESP="Cálculo solo para revisión en el modelo"';
                    field(StartingDate; JMCStartingDate)
                    {
                        Caption = 'Starting Date', Comment = 'ESP="Fecha inicial"';
                        ApplicationArea = All;
                        ToolTip = 'Specifies the first date of the calculation period. Accounting, sales and Alimentacion assemblies use posting dates; Catering assemblies use the service date or event date. Recipe costs are current, not historical.', Comment = 'ESP="Especifica la primera fecha del periodo de cálculo. Contabilidad, ventas y ensamblados de Alimentación usan la fecha de registro; los ensamblados de Catering usan la fecha de servicio o del evento. Los costes de receta son actuales, no históricos."';
                    }
                    field(EndingDate; JMCEndingDate)
                    {
                        Caption = 'Ending Date', Comment = 'ESP="Fecha final"';
                        ApplicationArea = All;
                        ToolTip = 'Specifies the last date of the calculation period. Catering assemblies use the service date or event date; other sources use their applicable posting or event date. Accounting closing entries are excluded.', Comment = 'ESP="Especifica la última fecha del periodo de cálculo. Los ensamblados de Catering usan la fecha de servicio o del evento; los demás orígenes usan la fecha de registro o del evento que corresponda. Se excluyen los asientos contables de cierre."';
                    }
                }
                group(JMCAppliedRules)
                {
                    Caption = 'Applied Filters and Rules (Read-only)', Comment = 'ESP="Filtros y reglas aplicados (solo lectura)"';
                    Editable = false;

                    field(JMCAccountingRules; JMCAccountingRulesLbl)
                    {
                        Caption = 'Accounting Selection', Comment = 'ESP="Selección contable"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(JMCCronusRules; JMCCronusRulesLbl)
                    {
                        Caption = 'Cronus Selection', Comment = 'ESP="Selección de Cronus"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(JMCResourceRules; JMCResourceRulesLbl)
                    {
                        Caption = 'Personnel Cost Selection', Comment = 'ESP="Selección del coste de personal"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(JMCProductionRules; JMCProductionRulesLbl)
                    {
                        Caption = 'Production Selection', Comment = 'ESP="Selección de producción"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(JMCDimensionRules; JMCDimensionRulesLbl)
                    {
                        Caption = 'Production Business Dimension', Comment = 'ESP="Dimensión de negocio de producción"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(JMCProductRules; JMCProductRulesLbl)
                    {
                        Caption = 'Model Product Selection', Comment = 'ESP="Selección de productos del modelo"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(JMCSalesRules; JMCSalesRulesLbl)
                    {
                        Caption = 'Sales Movement Selection', Comment = 'ESP="Selección de movimientos de venta"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(JMCRecipeRules; JMCRecipeRulesLbl)
                    {
                        Caption = 'Recipe Component Selection', Comment = 'ESP="Selección de componentes de receta"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(JMCEligibilityRules; JMCEligibilityRulesLbl)
                    {
                        Caption = 'Allocation Eligibility Rules', Comment = 'ESP="Reglas de aptitud para el reparto"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(JMCAllocationRules; JMCAllocationRulesLbl)
                    {
                        Caption = 'Allocation Grouping Rules', Comment = 'ESP="Reglas de agrupación del reparto"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(JMCUnrestrictedScope; JMCUnrestrictedScopeLbl)
                    {
                        Caption = 'Scope without Additional Filters', Comment = 'ESP="Ámbito sin filtros adicionales"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    var
        jmcCalculation: Codeunit "JMC Cost Model Calculation";
    begin
        jmcCalculation.Calculate(JMCModelCode, JMCStartingDate, JMCEndingDate, JMCAccountFilter);
    end;

    trigger OnPostReport()
    var
        jmcLine: Record "JMC Cost Model Line";
        jmcModel: Record "JMC Cost Model";
        jmcIssueCount: Integer;
        jmcCompletedMsg: Label 'The calculation against products has been saved in the model. Items, recipes, documents and ledger entries have not been modified.', Comment = 'ESP="Se ha guardado el cálculo contra productos en el modelo. No se han modificado productos, recetas, documentos ni movimientos."';
        jmcPartialMsg: Label 'Calculation saved for review. Lines with issues and no allocation: %1. Unallocated personnel cost: %2. Review Calculation Issue and unallocated accounting costs in the header. Personnel cost remains unallocated when a business has no eligible production quantity. No item or ledger data has been changed.', Comment = 'ESP="Cálculo guardado para revisión. Líneas con incidencia y sin reparto: %1. Coste de personal sin repartir: %2. Revise Incidencia del cálculo y los costes contables pendientes en cabecera. El coste de personal queda sin repartir cuando un negocio no tiene cantidad de fabricación apta. No se han modificado productos ni movimientos."';
    begin
        jmcLine.SetRange("JMC Model Code", JMCModelCode);
        jmcLine.SetFilter("JMC Calculation Issue", '<>%1', '');
        jmcIssueCount := jmcLine.Count();
        jmcModel.Get(JMCModelCode);
        if (jmcIssueCount > 0) or (jmcModel."JMC Sales Pending Industrial" <> 0) or (jmcModel."JMC Sales Pending Management" <> 0) or (jmcModel."JMC Resource Cost Pending" <> 0) then
            Message(jmcPartialMsg, jmcIssueCount, jmcModel."JMC Resource Cost Pending")
        else
            Message(jmcCompletedMsg);
    end;

    procedure SetModel(jmcCostModel: Record "JMC Cost Model")
    begin
        JMCModelCode := jmcCostModel."JMC Code";
        JMCStartingDate := jmcCostModel."JMC Starting Date";
        JMCEndingDate := jmcCostModel."JMC Ending Date";
        JMCAccountFilter := '6*';
        if JMCStartingDate = 0D then
            JMCStartingDate := CalcDate('<-CM>', WorkDate());
        if JMCEndingDate = 0D then
            JMCEndingDate := WorkDate();
    end;

    var
        JMCModelCode: Code[20];
        JMCStartingDate: Date;
        JMCEndingDate: Date;
        JMCAccountFilter: Text[250];
        JMCCronusRulesLbl: Label 'Cronus expenses are additional to accounting: only fixed expenses in the selected period, with an account starting with 6 and LINEA CATERING or ALIMENTACION, are included. The account must have an industrial or management cost classification. Expenses are added to the general fund and distributed using production percentages, including expenses linked to resources.', Comment = 'ESP="Los gastos de Cronus son adicionales a la contabilidad: solo se incluyen los gastos fijos del periodo seleccionado con cuenta que empieza por 6 y LINEA CATERING o ALIMENTACION. La cuenta debe tener clasificación de coste industrial o de gestión. Los gastos se suman al fondo general y se reparten según los porcentajes de producción, incluidos los vinculados a recursos."';
        JMCAccountingRulesLbl: Label 'Only G/L accounts whose number starts with 6 are considered. Within that group, fixed accounts classified as industrial or management are included. Variable and wholly unclassified accounts are excluded; incomplete fixed/blank-type classifications cause an error. The selected dates apply. Closing entries are excluded. Signed amounts are retained; negative cost amounts or no configured entries cause an error.', Comment = 'ESP="Solo se tienen en cuenta las cuentas contables cuyo número empieza por 6. Dentro de ese grupo se incluyen las cuentas fijas clasificadas como industrial o gestión. Se excluyen las variables y las cuentas sin ambas categorías; las clasificaciones incompletas de tipo fijo o vacío dan error. Se aplican las fechas seleccionadas. Se excluyen asientos de cierre. Se respetan los signos; los importes de coste negativos o la ausencia de movimientos configurados dan error."';
        JMCResourceRulesLbl: Label 'Fixed personnel: net income-statement G/L entries linked to fixed resources, within the selected dates and only for accounts whose number starts with 6, excluding closing entries. The configured annual deductions are subtracted in full, with a minimum result of zero. Split uses structure percentages. Non-fixed assembly personnel from posted assembly orders is assigned directly to the output product using the same period selection as the assembly output. Only events with status Realizado contribute event personnel costs, grouped under Catering using the event date and saved quantity times unit cost. Fixed and event personnel are allocated over eligible production quantities and included separately in Total Cost and EXWORK.', Comment = 'ESP="Personal fijo: movimientos contables de cuentas de resultados vinculados a recursos fijos, dentro de las fechas seleccionadas y solo para cuentas cuyo número empieza por 6, sin cierres. Se descuentan íntegramente los importes anuales configurados, con un resultado mínimo de cero. Se reparte con los porcentajes de estructura. El personal no fijo de pedidos de ensamblado registrados se asigna directamente al producto de salida usando la misma selección de periodo que la salida de ensamblado. Solo los eventos en estado REALIZADO aportan costes de personal de eventos, agrupados en Catering según la fecha del evento y la cantidad por coste unitario guardados. El personal fijo y de eventos se reparte sobre cantidades de fabricación aptas y se incluye por separado en Total coste y EXWORK."';
        JMCProductionRulesLbl: Label 'Assembly outputs use the item card default LINEA dimension. Alimentacion uses the posting date; Catering uses the earliest service date on posted invoices for the assembly event, or the event date if no invoice service date exists. Only Catering assemblies linked to an existing event with status Realizado are included. Catering output can be included even if posted after the selected period; available cost adjustments are included. Recalculate all costs after late posting or changes to service dates or event status. Intermediate consumption is deducted when its consuming assembly is included in the period.', Comment = 'ESP="Las salidas de ensamblado usan la dimensión predeterminada LINEA de la ficha del producto. Alimentación usa la fecha de registro; Catering utiliza la primera fecha de servicio de las facturas registradas del evento del ensamblado o la fecha del evento si no hay fecha de servicio en facturas. Solo se incluyen ensamblados de Catering vinculados a un evento existente en estado REALIZADO. Las salidas de Catering pueden incluirse aunque se registren después del periodo seleccionado; se incluyen los ajustes de coste disponibles. Calcule todos los costes de nuevo tras registros tardíos o cambios en fechas de servicio o estado del evento. El consumo intermedio se descuenta cuando el ensamblado que lo consume está incluido en el periodo."';
        JMCDimensionRulesLbl: Label 'Dimension LINEA is read from the item card default dimension. CATERING and ALIMENTACION are valid values; a missing/blank value or any other value on an item with nonzero output cost causes an error. Business net costs must be nonnegative and their total positive.', Comment = 'ESP="La dimensión LINEA se lee de la dimensión predeterminada en la ficha del producto. CATERING y ALIMENTACION son valores válidos; si un producto con coste de salida distinto de cero no tiene LINEA o tiene otro valor, se produce un error. Los costes por negocio deben ser no negativos y su suma positiva."';
        JMCProductRulesLbl: Label 'Items with assembly output in the selected period, with one row per item in its base unit. Each item is assigned to Catering or Industry using its default LINEA dimension, not its item number prefix. Blocked items with period output are included.', Comment = 'ESP="Productos con salidas de ensamblado en el periodo indicado, con una línea por producto en su unidad base. Cada producto se asigna a Catering o Alimentación según su dimensión predeterminada LINEA, no por el prefijo del número. Se incluyen productos bloqueados con salidas en el periodo."';
        JMCSalesRulesLbl: Label 'Item Ledger Entry: Sale, selected posting dates, nonzero base quantity, grouped by item across all sales units. Returns subtract; shipments not yet invoiced are included. Sales revenue is not used.', Comment = 'ESP="Movimiento producto: Venta, fechas de registro indicadas, cantidad base distinta de cero, agrupado por producto para todas las unidades de venta. Las devoluciones restan; incluye envíos pendientes de facturar. No utiliza ingresos de venta."';
        JMCRecipeRulesLbl: Label 'Current BOM Component for each parent item, Maquila = No. Item components use standard cost and their current unit conversion; resources use unit cost. No historical recipe/date filter or additional general costs. Base unit conversion must be 1; missing components/resources or invalid conversions produce line issues.', Comment = 'ESP="Componente lista materiales actual de cada producto padre, Maquila = No. Los componentes de producto usan coste estándar y su conversión actual; los recursos, coste unitario. Sin filtro histórico de receta/fecha ni costes generales adicionales. La conversión de unidad base debe ser 1; componentes/recursos ausentes o conversiones inválidas generan incidencias."';
        JMCEligibilityRulesLbl: Label 'Requires existing C01 in recipe version 0, a valid unit, positive recipe cost and positive production quantity. Ineligible lines stay visible without allocation; a business without eligible lines keeps its cost pending. Calculate All Costs reads C01 without applying anything to recipes.', Comment = 'ESP="Requiere C01 existente en versión 0 de receta, unidad válida, receta positiva y cantidad fabricada positiva. Las líneas no aptas siguen visibles sin reparto; un negocio sin aptos conserva su coste pendiente. Calcular todos los costes lee C01 sin aplicar nada a las recetas."';
        JMCAllocationRulesLbl: Label 'Industrial and management funds are assigned by business share of the net actual assembly output cost base, then allocated to eligible products in proportion to each item''s net actual output cost. A negative net cost for an item is treated as zero. Fixed and event personnel use eligible production quantities; non-fixed assembly personnel is assigned directly to its output product. Amounts are rounded separately to 0.01.', Comment = 'ESP="Los fondos industriales y de gestión se asignan según la proporción del coste real de las salidas de ensamblado de cada negocio y después se reparten entre productos aptos según el coste real de salida de cada uno. Si el coste de un producto es negativo, se considera cero. El personal fijo y de eventos usa las cantidades de fabricación aptas; el personal no fijo de ensamblado se asigna directamente a su producto de salida. Los importes se redondean por separado a 0,01."';
        JMCUnrestrictedScopeLbl: Label 'Current company. Accounting entries are restricted to G/L accounts whose number starts with 6. The selected dates apply. No additional location, customer, cost center, dimension or invoiced-only filter. No automatic direct-cost deductions or semivariable split. Only model results are replaced.', Comment = 'ESP="Empresa actual. Los movimientos contables se limitan a cuentas cuyo número empieza por 6. Se aplican las fechas seleccionadas. Sin filtros adicionales de almacén, cliente, centro de coste, dimensiones o solo facturados. Sin deducciones automáticas de costes directos ni separación semivariable. Solo se sustituyen resultados del modelo."';
}
