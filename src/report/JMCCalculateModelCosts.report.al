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

                    field(JMCAccountingRules; JMCAccountingRules)
                    {
                        Caption = 'Accounting Selection', Comment = 'ESP="Selección contable"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(JMCCronusRules; JMCCronusRules)
                    {
                        Caption = 'Cronus Selection', Comment = 'ESP="Selección de Cronus"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(JMCResourceRules; JMCResourceRules)
                    {
                        Caption = 'Personnel Cost Selection', Comment = 'ESP="Selección del coste de personal"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(JMCPayrollHistoryRules; JMCPayrollHistoryRulesLbl)
                    {
                        Caption = 'Historical Payroll Selection', Comment = 'ESP="Selección del histórico de nóminas"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(JMCProductionRules; JMCProductionRules)
                    {
                        Caption = 'Production Selection', Comment = 'ESP="Selección de producción"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(JMCDimensionRules; JMCDimensionRules)
                    {
                        Caption = 'Production Business Classification', Comment = 'ESP="Clasificación del negocio de producción"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                    field(JMCAllocationRules; JMCAllocationRules)
                    {
                        Caption = 'Allocation Grouping Rules', Comment = 'ESP="Reglas de agrupación del reparto"';
                        ApplicationArea = All;
                        MultiLine = true;
                    }
                }
            }
        }
    }

    trigger OnInitReport()
    var
        jmcCarriageReturn: Char;
        jmcLineFeed: Char;
        jmcLineBreak: Text;
        jmcParagraphBreak: Text;
    begin
        jmcCarriageReturn := 13;
        jmcLineFeed := 10;
        jmcLineBreak := Format(jmcCarriageReturn) + Format(jmcLineFeed);
        jmcParagraphBreak := jmcLineBreak + jmcLineBreak;
        JMCAccountingRules := StrSubstNo(JMCAccountingRulesLbl, jmcParagraphBreak);
        JMCCronusRules := StrSubstNo(JMCCronusRulesLbl, jmcParagraphBreak);
        JMCResourceRules := StrSubstNo(JMCResourceRulesLbl, jmcParagraphBreak);
        JMCProductionRules := StrSubstNo(JMCProductionRulesLbl, jmcLineBreak);
        JMCDimensionRules := StrSubstNo(JMCDimensionRulesLbl, jmcParagraphBreak);
        JMCAllocationRules := StrSubstNo(JMCAllocationRulesLbl, jmcParagraphBreak);
    end;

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
        JMCAccountingRules: Text;
        JMCCronusRules: Text;
        JMCResourceRules: Text;
        JMCProductionRules: Text;
        JMCDimensionRules: Text;
        JMCAllocationRules: Text;
        JMCPayrollHistoryRulesLbl: Label 'Consolidated historical payroll uses resource detail without linking G/L entries. Every G/L account found in resource detail, regardless of date, is excluded entirely from the G/L search, including other expenses. Resource detail is selected by the calculation period.', Comment = 'ESP="Las nóminas históricas consolidadas utilizan el detalle por recurso sin vincular movimientos contables. Toda cuenta presente en el detalle por recurso, con independencia de su fecha, se excluye por completo de la búsqueda contable, incluidos otros gastos. El detalle por recurso se selecciona por el periodo de cálculo."';
        JMCCronusRulesLbl: Label 'Cronus expenses are selected separately from G/L entries. Fixed and semivariable expenses in the selected period require an account starting with 6 other than 64000000, a CATERING or ALIMENTACION business line and no person resource.%1The account must be classified as industrial or management. Eligible expenses are added to the structure fund.', Comment = 'ESP="Los gastos de Cronus se seleccionan por separado de los movimientos contables. Los gastos fijos y semivariables del periodo requieren una cuenta que empiece por 6 distinta de 64000000, línea de negocio CATERING o ALIMENTACION y ningún recurso de tipo persona.%1La cuenta debe estar clasificada como industrial o gestión. Los gastos aptos se añaden al fondo de estructura."';
        JMCAccountingRulesLbl: Label 'Only G/L accounts starting with 6 are considered. Fixed accounts classified as industrial or management are included unless the account occurs in payroll resource detail at any date; all G/L entries of such accounts are excluded, including other expenses.%1Incomplete classifications cause an error. The selected dates and entry signs are respected and closing entries are excluded.%1Negative costs or missing configured entries cause an error.', Comment = 'ESP="Solo se consideran cuentas contables que empiezan por 6. Se incluyen las cuentas fijas clasificadas como industrial o gestión, salvo que la cuenta figure en el detalle de nóminas por recurso en cualquier fecha; se excluyen todos los movimientos contables de esas cuentas, incluidos otros gastos.%1Las clasificaciones incompletas producen un error. Se respetan las fechas seleccionadas y los signos de los movimientos y se excluyen los cierres.%1Los costes negativos o la falta de movimientos configurados producen un error."';
        JMCResourceRulesLbl: Label 'Only Person resources are considered for personnel costs. Fixed personnel uses resource payroll detail and eligible G/L entries for accounts absent from resource detail at any date.%1Direct assembly and event personnel is used for production analysis and the unapplied payroll difference; it is not added to product structure costs.%1Eligible events have status REALIZADO or RECHAZADO.', Comment = 'ESP="Solo se consideran recursos de tipo Persona para los costes de personal. El personal fijo utiliza el detalle de nóminas por recurso y los movimientos contables aptos de cuentas que no figuren en el detalle por recurso en ninguna fecha.%1El personal directo de ensamblados y eventos se utiliza para analizar la producción y la diferencia de nóminas no aplicadas; no se añade a los costes de estructura de los productos.%1Los eventos válidos tienen estado REALIZADO o RECHAZADO."';
        JMCProductionRulesLbl: Label 'Costs from lines of non-reversed posted assemblies are added. Machine resources are included, but Person resources are excluded.%1Alimentacion: the assembly posting date is used.%1Catering: the earliest invoice service date or the event date is used. Only events with status REALIZADO or RECHAZADO are considered.%1Event machines: machine assignments for events with status REALIZADO or RECHAZADO are also included, provided their date falls within the selected period. Cost is calculated using the recorded quantity and unit cost.', Comment = 'ESP="Se suman los costes de las líneas de los ensamblados registrados que no estén anulados. Se incluyen los recursos de tipo Máquina, pero se excluyen los de tipo Persona.%1Alimentación: se utiliza la fecha de registro del ensamblado.%1Catering: se utiliza la primera fecha de servicio de la factura o la fecha del evento. Solo se tienen en cuenta los eventos en estado REALIZADO y RECHAZADO.%1Máquinas en eventos: también se incluyen las asignaciones de máquinas de los eventos en estado REALIZADO y RECHAZADO, siempre que su fecha esté dentro del periodo seleccionado. El coste se calcula según la cantidad y el coste unitario registrado."';
        JMCDimensionRulesLbl: Label 'The business is identified by the first two letters of the parent item: CA corresponds to Catering and PT to Alimentacion. Items with other prefixes are excluded.%1If the total amount of a parent item is negative, it is treated as zero.', Comment = 'ESP="El negocio se identifica según las dos primeras letras del producto principal: CA corresponde a Catering y PT a Alimentación. Los productos con otros prefijos quedan excluidos.%1Si el importe total de un producto principal es negativo, se considera como cero."';
        JMCAllocationRulesLbl: Label 'Production totals already include direct personnel cost, although it is also shown separately to facilitate analysis.%1Fixed personnel is distributed using the resulting percentages.%1The positive difference between variable payroll and total direct personnel is included in industrial structure; a negative difference contributes zero.%1Industrial and management cost funds are distributed using each item''s production costs as a reference.', Comment = 'ESP="Los totales de producción ya incluyen el coste del personal directo, aunque este también se muestra por separado para facilitar su análisis.%1El personal fijo se distribuye utilizando los porcentajes obtenidos.%1La diferencia positiva entre nóminas variables y personal directo total se incluye en la estructura industrial; una diferencia negativa aporta cero.%1Los fondos de costes industriales y de gestión se reparten tomando como referencia los costes de producción de cada producto."';
}
