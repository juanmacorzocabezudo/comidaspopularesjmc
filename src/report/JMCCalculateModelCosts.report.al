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
        JMCPayrollHistoryRulesLbl: Label 'Fixed personnel also includes consolidated payroll history for the selected period, using the same account and resource filters as accounting. History and accounting amounts are added; the same payroll must not be included in both sources.', Comment = 'ESP="El personal fijo incluye también el histórico consolidado de nóminas del periodo seleccionado, con los mismos filtros de cuenta y recurso que la contabilidad. Se suman los importes de ambos orígenes; la misma nómina no debe estar incluida en los dos."';
        JMCCronusRulesLbl: Label 'Cronus expenses are added separately from accounting expenses. Only fixed expenses in the selected period with a G/L account starting with 6 and belonging to the CATERING or ALIMENTACION business line are included.%1The account must also be classified as an industrial or management cost. These expenses are added to the general fund and distributed using production percentages, including those associated with resources.', Comment = 'ESP="Los gastos de Cronus se añaden aparte de los gastos contables. Solo se tendrán en cuenta los gastos fijos del periodo seleccionado que tengan una cuenta contable que empiece por 6 y pertenezcan a la línea de CATERING o ALIMENTACIÓN.%1Además, la cuenta debe estar clasificada como coste industrial o de gestión. Estos gastos se sumarán al fondo general y se repartirán según los porcentajes de producción, incluyendo los que estén asociados a recursos."';
        JMCAccountingRulesLbl: Label 'Only G/L accounts starting with 6 are considered. Of these, only fixed accounts classified as industrial or management are included. Variable accounts and accounts without either classification are excluded.%1If a fixed account has an incomplete or blank classification, an error will be shown. The calculation uses the selected dates and excludes closing entries, always respecting the signs of the amounts.%1An error will also be shown if negative costs are detected or there are no configured entries.', Comment = 'ESP="Solo se tienen en cuenta las cuentas contables que empiezan por 6. Dentro de ellas, se incluyen únicamente las cuentas fijas clasificadas como industrial o gestión. Se excluyen las cuentas variables y las que no tienen ninguna de estas clasificaciones.%1Si una cuenta fija tiene una clasificación incompleta o está vacía, se mostrará un error. El cálculo tendrá en cuenta las fechas seleccionadas y excluirá los asientos de cierre, respetando siempre los signos de los importes.%1Si se detectan costes negativos o no existen movimientos configurados, también se mostrará un error."';
        JMCResourceRulesLbl: Label 'Only Person resources are considered when calculating personnel costs and deductions. Machines are excluded.%1Fixed personnel is calculated from G/L entries associated with fixed resources, within the selected period and relating to G/L accounts. The resulting amount is distributed according to the structure percentages.%1For assembly and event personnel, all Person resources are included regardless of their cost type.%1In assemblies, personnel cost is assigned directly to the resulting item, using the same selected period.%1For events, only those with status REALIZADO or RECHAZADO are considered. Their personnel costs are grouped under Catering and calculated using the event date and the recorded quantities and unit costs. Event assignments with a blank resource code are excluded from the calculation.', Comment = 'ESP="Solo se tienen en cuenta los recursos de tipo Persona para calcular los costes y descuentos de personal. Las máquinas quedan excluidas.%1El personal fijo se calcula a partir de los movimientos contables asociados a recursos fijos, dentro del periodo seleccionado y correspondientes a cuentas contables. El importe resultante se distribuye según los porcentajes de estructura.%1Para el personal de ensamblados y eventos se incluyen todos los recursos de tipo Persona, independientemente de su tipo de coste.%1En los ensamblados, el coste del personal se asigna directamente al producto obtenido, utilizando el mismo periodo seleccionado.%1En los eventos, únicamente se tienen en cuenta los que están en estado REALIZADO y RECHAZADO. Sus costes de personal se agrupan en Catering y se calculan utilizando la fecha del evento y las cantidades y costes unitarios registrados. Las asignaciones de eventos sin código de recurso se excluyen del cálculo."';
        JMCProductionRulesLbl: Label 'Costs from lines of non-reversed posted assemblies are added. Machine resources are included, but Person resources are excluded.%1Alimentacion: the assembly posting date is used.%1Catering: the earliest invoice service date or the event date is used. Only events with status REALIZADO or RECHAZADO are considered.%1Event machines: machine assignments for events with status REALIZADO or RECHAZADO are also included, provided their date falls within the selected period. Cost is calculated using the recorded quantity and unit cost.', Comment = 'ESP="Se suman los costes de las líneas de los ensamblados registrados que no estén anulados. Se incluyen los recursos de tipo Máquina, pero se excluyen los de tipo Persona.%1Alimentación: se utiliza la fecha de registro del ensamblado.%1Catering: se utiliza la primera fecha de servicio de la factura o la fecha del evento. Solo se tienen en cuenta los eventos en estado REALIZADO y RECHAZADO.%1Máquinas en eventos: también se incluyen las asignaciones de máquinas de los eventos en estado REALIZADO y RECHAZADO, siempre que su fecha esté dentro del periodo seleccionado. El coste se calcula según la cantidad y el coste unitario registrado."';
        JMCDimensionRulesLbl: Label 'The business is identified by the first two letters of the parent item: CA corresponds to Catering and PT to Alimentacion. Items with other prefixes are excluded.%1If the total amount of a parent item is negative, it is treated as zero.', Comment = 'ESP="El negocio se identifica según las dos primeras letras del producto principal: CA corresponde a Catering y PT a Alimentación. Los productos con otros prefijos quedan excluidos.%1Si el importe total de un producto principal es negativo, se considera como cero."';
        JMCAllocationRulesLbl: Label 'Production totals already include direct personnel cost, although it is also shown separately to facilitate analysis.%1Fixed personnel is distributed using the resulting percentages.%1Industrial and management cost funds are distributed using each item''s production costs as a reference.', Comment = 'ESP="Los totales de producción ya incluyen el coste del personal directo, aunque este también se muestra por separado para facilitar su análisis.%1El personal fijo se distribuye utilizando los porcentajes obtenidos.%1Por otro lado, los fondos de costes industriales y de gestión se reparten tomando como referencia los costes de producción de cada producto."';
}
