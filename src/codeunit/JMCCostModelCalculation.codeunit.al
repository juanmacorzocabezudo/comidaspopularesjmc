codeunit 53104 "JMC Cost Model Calculation"
{
    Permissions = tabledata "JMC Payroll Import Header" = R,
                  tabledata "JMC Payroll Posting Detail" = R;

    [CommitBehavior(CommitBehavior::Error)]
    procedure Calculate(jmcModelCode: Code[20]; jmcStartingDate: Date; jmcEndingDate: Date; jmcAccountFilter: Text[250])
    var
        jmcCostModel: Record "JMC Cost Model";
        jmcInvalidDatesErr: Label 'Enter a starting date and ending date in chronological order, without closing dates.', Comment = 'ESP="Introduzca fechas inicial y final en orden cronológico, sin fechas de cierre."';
        jmcNoBaseErr: Label 'Production and direct personnel costs total zero. Business percentages cannot be calculated.', Comment = 'ESP="La suma de los costes de producción y de personal directo es cero. No pueden calcularse los porcentajes por negocio."';
    begin
        if (jmcStartingDate = 0D) or (jmcEndingDate = 0D) or (jmcStartingDate > jmcEndingDate) or
           (NormalDate(jmcStartingDate) <> jmcStartingDate) or (NormalDate(jmcEndingDate) <> jmcEndingDate)
        then
            Error(jmcInvalidDatesErr);
        jmcAccountFilter := '6*';
        ResetCalculation();
        JMCDetail.Initialize(jmcModelCode);
        jmcCostModel.LockTable();
        jmcCostModel.Get(jmcModelCode);
        CheckPayrollImports(jmcStartingDate, jmcEndingDate);
        LoadPayrollAccounts();
        ReadProductionCosts(jmcCostModel, jmcStartingDate, jmcEndingDate);
        SynchronizeProducts(jmcModelCode, jmcStartingDate, jmcEndingDate);
        ReadPersonnelCosts(jmcCostModel, jmcStartingDate, jmcEndingDate, jmcAccountFilter);
        if jmcCostModel."JMC Catering Production Cost" + jmcCostModel."JMC Industry Production Cost" = 0
        then
            Error(jmcNoBaseErr);
        jmcCostModel.RecalculateAllocations();
        ReadFunds(jmcCostModel, jmcStartingDate, jmcEndingDate, jmcAccountFilter);
        jmcCostModel.ApplyAllocationPercentages();
        LoadLines(jmcModelCode);
        PrepareBases();
        AllocateFunds(jmcCostModel);
        SaveResults(jmcCostModel, jmcStartingDate, jmcEndingDate, jmcAccountFilter);
        JMCDetail.Save(jmcCostModel);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    procedure RecalculateProduction(jmcModelCode: Code[20])
    var
        jmcCostModel: Record "JMC Cost Model";
        jmcItem: Record Item;
        jmcSnapshotErr: Label 'Calculate all costs again before recalculating production quantities. The saved calculation inputs are incomplete or a product line was changed.', Comment = 'ESP="Calcule todos los costes de nuevo antes de recalcular las cantidades de fabricación. Los datos guardados están incompletos o se ha modificado una línea de producto."';
    begin
        ResetCalculation();
        jmcCostModel.LockTable();
        jmcCostModel.Get(jmcModelCode);
        jmcCostModel.TestField("JMC Calculated At");
        if not jmcCostModel."JMC Payroll Allocation Ready" or not jmcCostModel."JMC Personnel Sources Ready" or
           not JMCDetail.HasCentPrecision(jmcModelCode) or not JMCDetail.HasAllPersonnelSources(jmcModelCode) or
           not JMCDetail.HasInclusiveProductionSources(jmcModelCode) or
           not JMCDetail.HasPersonnelStructureTotals(jmcModelCode) or not JMCDetail.HasPayrollAccountExclusion(jmcModelCode)
        then
            Error(jmcSnapshotErr);
        jmcCostModel.ApplyAllocationPercentages();
        JMCDetail.InitializeSavedSources(jmcModelCode);
        LoadLines(jmcModelCode);
        JMCTempLines.Reset();
        if JMCDetail.SavedLineCount(jmcModelCode) <> JMCTempLines.Count() then
            Error(jmcSnapshotErr);
        if JMCTempLines.FindSet() then
            repeat
                jmcItem.Get(JMCTempLines."JMC Item No.");
                if jmcItem.Blocked then
                    Error(jmcSnapshotErr);
                if not JMCTempLines."JMC Production Inputs Ready" or
                   (JMCTempLines."JMC Business Line" = '') or
                   not JMCDetail.HasSavedLine(JMCTempLines)
                then
                    Error(jmcSnapshotErr);
                JMCTempLines."JMC Calculation Issue" := JMCTempLines."JMC Source Calculation Issue";
                SetProductionEligibility();
                if JMCTempLines."JMC Cost Value Type" = JMCTempLines."JMC Cost Value Type"::Percentage then begin
                    if JMCTempLines."JMC Recipe BOM Cost" <= 0 then
                        Error(jmcSnapshotErr);
                    JMCTempLines."JMC Recipe C01 Cost Type" := JMCTempLines."JMC Recipe C01 Cost Type"::Percentage;
                    JMCTempLines."JMC Final Cost" := ConvertPercentageToAmount(
                        JMCTempLines."JMC Final Cost", JMCTempLines."JMC Recipe BOM Cost");
                    JMCTempLines."JMC Cost Value Type" := JMCTempLines."JMC Cost Value Type"::Amount;
                end;
                if JMCTempLines."JMC Allocation Eligible" then
                    if not JMCRecipeCosts.ContainsKey(JMCTempLines."JMC Item No.") then
                        JMCRecipeCosts.Add(JMCTempLines."JMC Item No.", JMCTempLines."JMC Recipe BOM Cost" / JMCTempLines."JMC Production Unit Factor");
                JMCTempLines.Modify(false);
            until JMCTempLines.Next() = 0;
        BuildBases();
        AllocateFunds(jmcCostModel);
        SaveResults(jmcCostModel, jmcCostModel."JMC Starting Date", jmcCostModel."JMC Ending Date", jmcCostModel."JMC Account Filter");
        JMCDetail.Save(jmcCostModel);
    end;

    local procedure ResetCalculation()
    begin
        JMCTempLines.Reset();
        JMCTempLines.DeleteAll(false);
        Clear(JMCRecipeCosts);
        Clear(JMCItemIssues);
        Clear(JMCProductionQuantities);
        Clear(JMCProductionCostBases);
        Clear(JMCProductionBusinesses);
        Clear(JMCSelectedAssemblies);
        Clear(JMCSelectedAssemblyBusinesses);
        Clear(JMCSelectedAssemblyItems);
        Clear(JMCEventDates);
        Clear(JMCInvoiceServiceDates);
        JMCPositiveFixedPersonnelBeforeDeduction := false;
        Clear(JMCItemDirectPersonnel);
        Clear(JMCSalesBaseTotals);
        Clear(JMCBases);
        Clear(JMCBusinessQuantityBases);
        Clear(JMCPendingFunds);
        Clear(JMCCheckedPayrollImports);
        Clear(JMCPayrollAccounts);
    end;

    local procedure CheckPayrollImports(jmcStartingDate: Date; jmcEndingDate: Date)
    var
        jmcHeader: Record "JMC Payroll Import Header";
        jmcEntry: Record "G/L Entry";
    begin
        jmcHeader.SetRange("JMC Consolidated Journal", true);
        jmcHeader.SetFilter("JMC Status", '%1|%2', jmcHeader."JMC Status"::"Journal Created", jmcHeader."JMC Status"::Processed);
        jmcHeader.SetFilter("JMC Date From", '..%1', jmcEndingDate);
        jmcHeader.SetFilter("JMC Date To", '%1..', jmcStartingDate);
        if jmcHeader.FindSet() then
            repeat
                CheckPayrollImport(jmcHeader."JMC No.");
            until jmcHeader.Next() = 0;
        jmcHeader.Reset();
        jmcHeader.SetRange("JMC Historical", true);
        jmcHeader.SetFilter("JMC Status", '%1|%2|%3', jmcHeader."JMC Status"::Pending,
            jmcHeader."JMC Status"::Validated, jmcHeader."JMC Status"::"History Archived");
        jmcHeader.SetFilter("JMC Date From", '..%1', jmcEndingDate);
        jmcHeader.SetFilter("JMC Date To", '%1..', jmcStartingDate);
        if jmcHeader.FindSet() then
            repeat
                CheckPayrollImport(jmcHeader."JMC No.");
            until jmcHeader.Next() = 0;
        jmcEntry.SetRange("Posting Date", jmcStartingDate, jmcEndingDate);
        jmcEntry.SetFilter("JMC Payroll Import No.", '<>%1', 0);
        jmcEntry.SetLoadFields("JMC Payroll Import No.");
        if jmcEntry.FindSet() then
            repeat
                CheckPayrollImport(jmcEntry."JMC Payroll Import No.");
            until jmcEntry.Next() = 0;
    end;

    local procedure CheckPayrollImport(jmcImportNo: Integer)
    var
        jmcHeader: Record "JMC Payroll Import Header";
        jmcEntry: Record "G/L Entry";
        jmcDetail: Record "JMC Payroll Posting Detail";
        jmcReconciliation: Codeunit "JMC Payroll Reconciliation";
        jmcUnprocessedErr: Label 'Payroll import %1 has posted entries but is not processed. Reconcile and mark it as processed before calculating costs.', Comment = 'ESP="La importación de nóminas %1 tiene movimientos registrados pero no está procesada. Concilíela y márquela como procesada antes de calcular los costes."';
        jmcUntracedErr: Label 'Payroll import %1 was created without posting trace. Review and reconcile it before calculating costs.', Comment = 'ESP="La importación de nóminas %1 se creó sin trazabilidad contable. Revísela y concíliela antes de calcular costes."';
        jmcInvalidPayrollStateErr: Label 'Payroll import %1 has an unexpected status for its posted entries or resource detail.', Comment = 'ESP="La importación de nóminas %1 tiene un estado inesperado para sus movimientos registrados o su detalle por recurso."';
        jmcHistoryPendingErr: Label 'Historical payroll import %1 must be consolidated before calculating costs.', Comment = 'ESP="La importación histórica de nóminas %1 debe consolidarse antes de calcular los costes."';
        jmcHistoryDetailErr: Label 'Historical payroll import %1 has no resource detail. Review the import before calculating costs.', Comment = 'ESP="La importación histórica de nóminas %1 no tiene detalle por recurso. Revise la importación antes de calcular los costes."';
    begin
        if JMCCheckedPayrollImports.ContainsKey(jmcImportNo) then
            exit;
        jmcHeader.Get(jmcImportNo);
        if jmcHeader."JMC Historical" then begin
            if jmcHeader."JMC Status" <> jmcHeader."JMC Status"::"History Archived" then
                Error(jmcHistoryPendingErr, jmcImportNo);
            jmcDetail.SetRange("JMC Import No.", jmcImportNo);
            if jmcDetail.IsEmpty() then
                Error(jmcHistoryDetailErr, jmcImportNo);
            JMCCheckedPayrollImports.Add(jmcImportNo, true);
            exit;
        end;
        jmcHeader.TestField("JMC Consolidated Journal", true);
        if not jmcHeader."JMC Payroll Trace Enabled" then
            Error(jmcUntracedErr, jmcImportNo);
        if not (jmcHeader."JMC Status" in [jmcHeader."JMC Status"::"Journal Created", jmcHeader."JMC Status"::Processed]) then
            Error(jmcInvalidPayrollStateErr, jmcImportNo);
        if jmcHeader."JMC Status" = jmcHeader."JMC Status"::Processed then
            jmcReconciliation.VerifyPostedImport(jmcHeader)
        else begin
            jmcEntry.SetRange("JMC Payroll Import No.", jmcImportNo);
            if not jmcEntry.IsEmpty() then
                Error(jmcUnprocessedErr, jmcImportNo);
        end;
        JMCCheckedPayrollImports.Add(jmcImportNo, true);
    end;

    local procedure LoadPayrollAccounts()
    var
        jmcDetail: Record "JMC Payroll Posting Detail";
    begin
        jmcDetail.SetLoadFields("JMC G/L Account No.");
        if jmcDetail.FindSet() then
            repeat
                jmcDetail.TestField("JMC G/L Account No.");
                if not JMCPayrollAccounts.ContainsKey(jmcDetail."JMC G/L Account No.") then
                    JMCPayrollAccounts.Add(jmcDetail."JMC G/L Account No.", true);
            until jmcDetail.Next() = 0;
    end;

    local procedure ReadProductionCosts(var jmcCostModel: Record "JMC Cost Model"; jmcStartingDate: Date; jmcEndingDate: Date)
    var
        jmcPostedHeader: Record "Posted Assembly Header";
        jmcPostedLine: Record "Posted Assembly Line";
        jmcResource: Record Resource;
        jmcItemNo: Code[20];
        jmcCateringCost: Decimal;
        jmcIndustryCost: Decimal;
        jmcBusiness: Code[20];
        jmcEffectiveDate: Date;
        jmcOffsetAmount: Decimal;
        jmcIncludeLine: Boolean;
        jmcNoAssembliesErr: Label 'No eligible posted assemblies were found in this period.', Comment = 'ESP="No se han encontrado ensamblados registrados aptos en este periodo."';
    begin
        ReadInvoiceServiceDates();
        jmcPostedHeader.SetRange(Reversed, false);
        jmcPostedHeader.SetFilter("Item No.", 'CA*|PT*');
        if jmcPostedHeader.FindSet() then
            repeat
                jmcItemNo := jmcPostedHeader."Item No.";
                if CopyStr(jmcItemNo, 1, 2) = 'CA' then begin
                    jmcBusiness := 'CATERING';
                    jmcEffectiveDate := GetCateringDate(jmcPostedHeader.NoEvento);
                end else begin
                    jmcBusiness := 'ALIMENTACION';
                    jmcEffectiveDate := jmcPostedHeader."Posting Date";
                end;
                if (jmcEffectiveDate >= jmcStartingDate) and (jmcEffectiveDate <= jmcEndingDate) then begin
                    AddSelectedAssembly(jmcPostedHeader, jmcBusiness, jmcEffectiveDate);
                    jmcPostedLine.SetRange("Document No.", jmcPostedHeader."No.");
                    if jmcPostedLine.FindSet() then
                        repeat
                            jmcIncludeLine := true;
                            if jmcPostedLine.Type = jmcPostedLine.Type::Resource then begin
                                jmcResource.Get(jmcPostedLine."No.");
                                jmcIncludeLine := jmcResource.Type = jmcResource.Type::Machine;
                            end;
                            if jmcIncludeLine then begin
                                JMCProductionCostBases.Set(jmcItemNo, JMCProductionCostBases.Get(jmcItemNo) + RoundAmount(jmcPostedLine."Cost Amount"));
                                JMCDetail.AddProductionLine(jmcPostedHeader, jmcPostedLine, jmcBusiness, jmcEffectiveDate);
                            end;
                        until jmcPostedLine.Next() = 0;
                end;
            until jmcPostedHeader.Next() = 0;
        if JMCSelectedAssemblies.Count() = 0 then
            Error(jmcNoAssembliesErr);
        foreach jmcItemNo in JMCProductionCostBases.Keys do begin
            jmcOffsetAmount := JMCProductionCostBases.Get(jmcItemNo);
            if jmcOffsetAmount < 0 then begin
                JMCDetail.AddProductionZeroAdjustment(jmcItemNo, JMCProductionBusinesses.Get(jmcItemNo), jmcOffsetAmount);
                JMCProductionCostBases.Set(jmcItemNo, 0);
                jmcOffsetAmount := 0;
            end;
            if jmcOffsetAmount > 0 then
                case JMCProductionBusinesses.Get(jmcItemNo) of
                    'CATERING':
                        jmcCateringCost += jmcOffsetAmount;
                    'ALIMENTACION':
                        jmcIndustryCost += jmcOffsetAmount;
                end;
        end;
        jmcCostModel."JMC Catering Production Cost" := jmcCateringCost;
        jmcCostModel."JMC Industry Production Cost" := jmcIndustryCost;
        jmcCostModel."JMC Production Dimension" := 'PREFIJOS';
    end;

    local procedure AddSelectedAssembly(jmcHeader: Record "Posted Assembly Header"; jmcBusiness: Code[20]; jmcEffectiveDate: Date)
    var
        jmcItemNo: Code[20];
        jmcQuantityErr: Label 'Posted assembly %1 must have a positive base quantity.', Comment = 'ESP="El ensamblado registrado %1 debe tener una cantidad base positiva."';
    begin
        if jmcHeader."Quantity (Base)" <= 0 then
            Error(jmcQuantityErr, jmcHeader."No.");
        jmcItemNo := jmcHeader."Item No.";
        JMCSelectedAssemblyItems.Add(jmcHeader."No.", jmcItemNo);
        JMCSelectedAssemblies.Add(jmcHeader."No.", jmcEffectiveDate);
        JMCSelectedAssemblyBusinesses.Add(jmcHeader."No.", jmcBusiness);
        if not JMCProductionBusinesses.ContainsKey(jmcItemNo) then
            JMCProductionBusinesses.Add(jmcItemNo, jmcBusiness);
        if JMCProductionQuantities.ContainsKey(jmcItemNo) then
            JMCProductionQuantities.Set(jmcItemNo, JMCProductionQuantities.Get(jmcItemNo) + jmcHeader."Quantity (Base)")
        else
            JMCProductionQuantities.Add(jmcItemNo, jmcHeader."Quantity (Base)");
        if not JMCProductionCostBases.ContainsKey(jmcItemNo) then
            JMCProductionCostBases.Add(jmcItemNo, 0);
        JMCDetail.AddAssemblySelection(jmcHeader, jmcBusiness, jmcEffectiveDate);
    end;

    local procedure ReadInvoiceServiceDates()
    var
        jmcInvoice: Record "Sales Invoice Header";
        jmcDate: Date;
    begin
        jmcInvoice.SetFilter(NoEvento, '<>%1', '');
        jmcInvoice.SetFilter("Fecha Servicio", '<>%1', 0D);
        jmcInvoice.SetLoadFields(NoEvento, "Fecha Servicio");
        if jmcInvoice.FindSet() then
            repeat
                if JMCInvoiceServiceDates.Get(jmcInvoice.NoEvento, jmcDate) then begin
                    if jmcInvoice."Fecha Servicio" < jmcDate then
                        JMCInvoiceServiceDates.Set(jmcInvoice.NoEvento, jmcInvoice."Fecha Servicio");
                end else
                    JMCInvoiceServiceDates.Add(jmcInvoice.NoEvento, jmcInvoice."Fecha Servicio");
            until jmcInvoice.Next() = 0;
    end;

    local procedure GetCateringDate(jmcEventNo: Code[20]): Date
    var
        jmcEvent: Record Evento;
        jmcDate: Date;
    begin
        if jmcEventNo = '' then
            exit(0D);
        if JMCEventDates.ContainsKey(jmcEventNo) then
            exit(JMCEventDates.Get(jmcEventNo));
        if not jmcEvent.Get(jmcEventNo) then begin
            JMCEventDates.Add(jmcEventNo, 0D);
            exit(0D);
        end;
        if not (jmcEvent.Estado in [jmcEvent.Estado::Realizado, jmcEvent.Estado::Rechazado]) then begin
            JMCEventDates.Add(jmcEventNo, 0D);
            exit(0D);
        end;
        if not JMCInvoiceServiceDates.Get(jmcEventNo, jmcDate) then begin
            jmcEvent.TestField("Fecha Evento");
            jmcDate := jmcEvent."Fecha Evento";
        end;
        JMCEventDates.Add(jmcEventNo, jmcDate);
        exit(jmcDate);
    end;

    local procedure ReadFunds(var jmcCostModel: Record "JMC Cost Model"; jmcStartingDate: Date; jmcEndingDate: Date; jmcAccountFilter: Text[250])
    var
        jmcAccount: Record "G/L Account";
        jmcEntry: Record "G/L Entry";
        jmcCronus: Record "JMC Cronus";
        jmcFunds: array[2] of Decimal;
        jmcClassification: Integer;
        jmcHasEntries: Boolean;
        jmcPartialErr: Label 'Account %1 has only one cost category filled in. Complete both fields or clear both before calculating.', Comment = 'ESP="La cuenta %1 solo tiene una categoría de coste informada. Complete ambos campos o vacíe ambos antes de calcular."';
        jmcNoEntriesErr: Label 'No non-closing ledger entries were found for configured fixed-cost accounts in this period and account filter.', Comment = 'ESP="No se han encontrado movimientos contables sin cierre de cuentas configuradas de coste fijo para este periodo y filtro."';
        jmcNegativeErr: Label 'The amount for cost type %1 and classification %2 is negative (%3). Review accounts, signs and period; credits are not converted to expenses.', Comment = 'ESP="El importe del tipo de coste %1 y clasificación %2 es negativo (%3). Revise cuentas, signos y periodo; los abonos no se convierten en gastos."';
        jmcCronusClassificationErr: Label 'Cronus entry %1 uses account %2 without a cost classification. Classify the account before calculating.', Comment = 'ESP="El movimiento de Cronus %1 utiliza la cuenta %2 sin clasificación de coste. Clasifique la cuenta antes de calcular."';
        jmcCronusSignErr: Label 'Cronus expense %1 has a positive amount. Correct the movement before calculating.', Comment = 'ESP="El gasto de Cronus %1 tiene un importe positivo. Corrija el movimiento antes de calcular."';
    begin
        if jmcAccountFilter <> '' then
            jmcAccount.SetFilter("No.", jmcAccountFilter);
        jmcAccount.SetFilter("JMC Cost Type", '%1|%2', jmcAccount."JMC Cost Type"::Fixed, jmcAccount."JMC Cost Type"::" ");
        if jmcAccount.FindSet() then
            repeat
                if not JMCPayrollAccounts.ContainsKey(jmcAccount."No.") and
                   ((jmcAccount."JMC Cost Type" <> jmcAccount."JMC Cost Type"::" ") or
                    (jmcAccount."JMC Cost Classification" <> jmcAccount."JMC Cost Classification"::" "))
                then begin
                    jmcClassification := jmcAccount."JMC Cost Classification".AsInteger();
                    jmcEntry.SetRange("G/L Account No.", jmcAccount."No.");
                    jmcEntry.SetRange("Posting Date", jmcStartingDate, jmcEndingDate);
                    jmcEntry.SetLoadFields(Amount, "Posting Date", "Document No.", Description, "JMC Resource No.", "JMC Payroll Import No.");
                    if jmcEntry.FindSet() then
                        repeat
                            if jmcEntry."JMC Payroll Import No." <> 0 then
                                CheckPayrollImport(jmcEntry."JMC Payroll Import No.");
                            if (jmcEntry."Posting Date" = NormalDate(jmcEntry."Posting Date")) and
                               (jmcEntry."JMC Resource No." = '') and
                               (jmcEntry."JMC Payroll Import No." = 0)
                            then begin
                                if (jmcAccount."JMC Cost Type" = jmcAccount."JMC Cost Type"::" ") or
                                   (jmcAccount."JMC Cost Classification" = jmcAccount."JMC Cost Classification"::" ")
                                then
                                    Error(jmcPartialErr, jmcAccount."No.");
                                jmcFunds[jmcClassification] += RoundAmount(jmcEntry.Amount);
                                jmcHasEntries := true;
                                JMCDetail.AddAccounting(jmcEntry, jmcAccount);
                            end;
                        until jmcEntry.Next() = 0;
                end;
            until jmcAccount.Next() = 0;
        jmcCronus.SetRange("JMC Posting Date", jmcStartingDate, jmcEndingDate);
        jmcCronus.SetRange("JMC Movement Type", jmcCronus."JMC Movement Type"::Expense);
        jmcCronus.SetFilter("JMC G/L Account No.", '%1&<>%2', jmcAccountFilter, '64000000');
        jmcCronus.SetFilter("JMC Business Line", '%1|%2', 'CATERING', 'ALIMENTACION');
        jmcCronus.SetRange("JMC Resource No.", '');
        if jmcCronus.FindSet() then
            repeat
                if jmcCronus."JMC Posting Date" = NormalDate(jmcCronus."JMC Posting Date") then begin
                    jmcAccount.Get(jmcCronus."JMC G/L Account No.");
                    if jmcAccount."JMC Cost Type" in [jmcAccount."JMC Cost Type"::Fixed, jmcAccount."JMC Cost Type"::Semivariable] then begin
                        if jmcCronus."JMC Amount" > 0 then
                            Error(jmcCronusSignErr, jmcCronus."JMC Entry No.");
                        jmcClassification := jmcAccount."JMC Cost Classification".AsInteger();
                        if not (jmcClassification in [1, 2]) then
                            Error(jmcCronusClassificationErr, jmcCronus."JMC Entry No.", jmcAccount."No.");
                        jmcFunds[jmcClassification] -= RoundAmount(jmcCronus."JMC Amount");
                        jmcHasEntries := true;
                        JMCDetail.AddCronus(jmcCronus, jmcAccount);
                    end;
                end;
            until jmcCronus.Next() = 0;
        jmcCostModel."JMC Unapplied Payroll Cost" := jmcCostModel."JMC Variable Payroll Cost" -
            jmcCostModel."JMC Catering Direct Personnel" - jmcCostModel."JMC Industry Direct Personnel";
        if jmcCostModel."JMC Unapplied Payroll Cost" < 0 then
            jmcCostModel."JMC Unapplied Payroll Cost" := 0;
        jmcCostModel."JMC Payroll Allocation Ready" := true;
        if not jmcHasEntries and not JMCPositiveFixedPersonnelBeforeDeduction and (jmcCostModel."JMC Fixed Resource Cost" = 0) and
           (jmcCostModel."JMC Unapplied Payroll Cost" = 0) and
           (jmcCostModel."JMC Catering Direct Personnel" = 0) and (jmcCostModel."JMC Industry Direct Personnel" = 0)
        then
            Error(jmcNoEntriesErr);
        for jmcClassification := 1 to 2 do begin
            if jmcFunds[jmcClassification] < 0 then
                Error(jmcNegativeErr, Enum::"JMC Cost Type"::Fixed, Enum::"JMC Cost Classification".FromInteger(jmcClassification), jmcFunds[jmcClassification]);
            jmcFunds[jmcClassification] := RoundAmount(jmcFunds[jmcClassification]);
        end;
        jmcFunds[1] += jmcCostModel."JMC Unapplied Payroll Cost";
        jmcCostModel."JMC Fixed Industrial Fund" := jmcFunds[1];
        jmcCostModel."JMC Variable Industrial Fund" := 0;
        jmcCostModel."JMC Fixed Management Fund" := jmcFunds[2];
        jmcCostModel."JMC Variable Management Fund" := 0;
        jmcCostModel.Validate("JMC Total Structure Cost", jmcFunds[1] + jmcFunds[2] + jmcCostModel."JMC Fixed Resource Cost");
    end;

    local procedure ReadPersonnelCosts(var jmcCostModel: Record "JMC Cost Model"; jmcStartingDate: Date; jmcEndingDate: Date; jmcAccountFilter: Text[250])
    var
        jmcEntry: Record "G/L Entry";
        jmcPayrollPostingDetail: Record "JMC Payroll Posting Detail";
        jmcPayrollHeader: Record "JMC Payroll Import Header";
        jmcAccount: Record "G/L Account";
        jmcResource: Record Resource;
        jmcDeduction: Record "JMC Personnel Deduction";
        jmcFixed: Decimal;
        jmcVariablePayroll: array[2] of Decimal;
        jmcDeductionTotal: Decimal;
        jmcAmount: Decimal;
        jmcDirect: array[2] of Decimal;
        jmcNegativeCostErr: Label 'Net personnel cost is negative for %1 (%2). Review the source expenses and period.', Comment = 'ESP="El coste de personal es negativo para %1 (%2). Revise los gastos de origen y el periodo."';
        jmcDeductionLbl: Label 'Annual fixed personnel deduction', Comment = 'ESP="Descuento anual de personal fijo"';
        jmcLimitLbl: Label 'Fixed personnel deduction limited to available cost', Comment = 'ESP="Descuento de personal fijo limitado al coste disponible"';
    begin
        jmcEntry.SetRange("Posting Date", jmcStartingDate, jmcEndingDate);
        jmcEntry.SetFilter("JMC Resource No.", '<>%1', '');
        if jmcAccountFilter <> '' then
            jmcEntry.SetFilter("G/L Account No.", jmcAccountFilter);
        if jmcEntry.FindSet() then
            repeat
                if jmcEntry."JMC Payroll Import No." <> 0 then
                    CheckPayrollImport(jmcEntry."JMC Payroll Import No.");
                if not JMCPayrollAccounts.ContainsKey(jmcEntry."G/L Account No.") then begin
                    jmcAccount.Get(jmcEntry."G/L Account No.");
                    if (jmcEntry."Posting Date" = NormalDate(jmcEntry."Posting Date")) and
                       (jmcAccount."Income/Balance" = jmcAccount."Income/Balance"::"Income Statement")
                    then begin
                        jmcResource.Get(jmcEntry."JMC Resource No.");
                        if jmcResource.Type = jmcResource.Type::Person then begin
                            jmcResource.TestField("JMC Cost Type");
                            jmcAmount := RoundAmount(jmcEntry.Amount);
                            if jmcResource."JMC Cost Type" = jmcResource."JMC Cost Type"::Fixed then begin
                                jmcFixed += jmcAmount;
                                JMCDetail.AddPersonnelSource(Database::"G/L Entry", jmcEntry."Entry No.", jmcEntry."Posting Date", jmcEntry."Document No.", jmcResource."No.", jmcEntry.Description, '', jmcAmount, 0, jmcEntry."Posting Date");
                            end else
                                if jmcResource."JMC Cost Type" = jmcResource."JMC Cost Type"::Variable then
                                    jmcVariablePayroll[1] += jmcAmount;
                        end;
                    end;
                end;
            until jmcEntry.Next() = 0;
        jmcPayrollPostingDetail.SetRange("JMC Posting Date", jmcStartingDate, jmcEndingDate);
        jmcPayrollPostingDetail.SetFilter("JMC Resource No.", '<>%1', '');
        if jmcAccountFilter <> '' then
            jmcPayrollPostingDetail.SetFilter("JMC G/L Account No.", jmcAccountFilter);
        if jmcPayrollPostingDetail.FindSet() then
            repeat
                jmcPayrollHeader.Get(jmcPayrollPostingDetail."JMC Import No.");
                if jmcPayrollHeader."JMC Historical" then
                    jmcPayrollHeader.TestField("JMC Status", jmcPayrollHeader."JMC Status"::"History Archived")
                else
                    jmcPayrollHeader.TestField("JMC Status", jmcPayrollHeader."JMC Status"::Processed);
                CheckPayrollImport(jmcPayrollPostingDetail."JMC Import No.");
                jmcAccount.Get(jmcPayrollPostingDetail."JMC G/L Account No.");
                if (jmcPayrollPostingDetail."JMC Posting Date" = NormalDate(jmcPayrollPostingDetail."JMC Posting Date")) and
                   (jmcAccount."Income/Balance" = jmcAccount."Income/Balance"::"Income Statement")
                then begin
                    jmcResource.Get(jmcPayrollPostingDetail."JMC Resource No.");
                    if jmcResource.Type = jmcResource.Type::Person then begin
                        jmcResource.TestField("JMC Cost Type");
                        jmcAmount := RoundAmount(jmcPayrollPostingDetail."JMC Amount");
                        if jmcResource."JMC Cost Type" = jmcResource."JMC Cost Type"::Fixed then begin
                            jmcFixed += jmcAmount;
                            JMCDetail.AddPayrollPostingDetail(jmcPayrollPostingDetail);
                        end else
                            if jmcResource."JMC Cost Type" = jmcResource."JMC Cost Type"::Variable then
                                if jmcPayrollHeader."JMC Historical" then
                                    jmcVariablePayroll[2] += jmcAmount
                                else
                                    jmcVariablePayroll[1] += jmcAmount;
                    end;
                end;
            until jmcPayrollPostingDetail.Next() = 0;
        ReadAssemblyPersonnel(jmcStartingDate, jmcEndingDate, jmcDirect);
        ReadEventResources(jmcCostModel, jmcStartingDate, jmcEndingDate, jmcDirect);
        if jmcFixed < 0 then
            Error(jmcNegativeCostErr, jmcCostModel.FieldCaption("JMC Fixed Resource Cost"), jmcFixed);
        JMCPositiveFixedPersonnelBeforeDeduction := jmcFixed > 0;
        if jmcDirect[1] < 0 then
            Error(jmcNegativeCostErr, 'CATERING', jmcDirect[1]);
        if jmcDirect[2] < 0 then
            Error(jmcNegativeCostErr, 'ALIMENTACION', jmcDirect[2]);
        jmcCostModel."JMC Fixed Personnel Gross" := RoundAmount(jmcFixed);
        jmcCostModel."JMC Personnel Breakdown Ready" := true;
        jmcDeduction.SetRange("JMC Model Code", jmcCostModel."JMC Code");
        if jmcDeduction.FindSet() then
            repeat
                jmcDeduction.TestField("JMC Resource No.");
                jmcResource.Get(jmcDeduction."JMC Resource No.");
                if jmcResource.Type = jmcResource.Type::Person then begin
                    jmcResource.TestField("JMC Cost Type", jmcResource."JMC Cost Type"::Fixed);
                    if jmcDeduction."JMC Annual Amount" < 0 then
                        jmcDeduction.FieldError("JMC Annual Amount");
                    if jmcDeduction."JMC Annual Amount" <> 0 then begin
                        jmcAmount := RoundAmount(jmcDeduction."JMC Annual Amount");
                        jmcDeductionTotal += jmcAmount;
                        JMCDetail.AddPersonnelSource(0, 0, 0D, '', jmcDeduction."JMC Resource No.", jmcDeductionLbl, '', -jmcAmount, 0, 0D);
                    end;
                end;
            until jmcDeduction.Next() = 0;
        jmcFixed -= jmcDeductionTotal;
        if jmcFixed < 0 then begin
            JMCDetail.AddPersonnelSource(0, 0, 0D, '', '', jmcLimitLbl, '', -jmcFixed, 0, 0D);
            jmcFixed := 0;
        end;
        jmcCostModel."JMC Fixed Resource Cost" := RoundAmount(jmcFixed);
        jmcCostModel."JMC Variable Payroll G_L" := jmcVariablePayroll[1];
        jmcCostModel."JMC Variable Payroll History" := jmcVariablePayroll[2];
        jmcCostModel."JMC Variable Payroll Cost" := RoundAmount(jmcVariablePayroll[1] + jmcVariablePayroll[2]);
        jmcCostModel."JMC Payroll Comparison Ready" := true;
        jmcCostModel."JMC Catering Direct Personnel" := RoundAmount(jmcDirect[1]);
        jmcCostModel."JMC Industry Direct Personnel" := RoundAmount(jmcDirect[2]);
        jmcCostModel."JMC Catering Production Cost" += jmcCostModel."JMC Catering Direct Personnel";
        jmcCostModel."JMC Industry Production Cost" += jmcCostModel."JMC Industry Direct Personnel";
        jmcCostModel."JMC Personnel Sources Ready" := true;
    end;

    local procedure ReadAssemblyPersonnel(jmcStartingDate: Date; jmcEndingDate: Date; var jmcDirect: array[2] of Decimal)
    var
        jmcPostedHeader: Record "Posted Assembly Header";
        jmcDocumentNo: Code[20];
    begin
        jmcPostedHeader.SetRange("Posting Date", jmcStartingDate, jmcEndingDate);
        jmcPostedHeader.SetRange(Reversed, false);
        if jmcPostedHeader.FindSet() then
            repeat
                ReadAssemblyPersonnelHeader(jmcPostedHeader, jmcDirect);
            until jmcPostedHeader.Next() = 0;
        foreach jmcDocumentNo in JMCSelectedAssemblies.Keys do
            if jmcPostedHeader.Get(jmcDocumentNo) then
                if not jmcPostedHeader.Reversed and
                   ((jmcPostedHeader."Posting Date" < jmcStartingDate) or (jmcPostedHeader."Posting Date" > jmcEndingDate))
                then
                    ReadAssemblyPersonnelHeader(jmcPostedHeader, jmcDirect);
    end;

    local procedure ReadAssemblyPersonnelHeader(jmcPostedHeader: Record "Posted Assembly Header"; var jmcDirect: array[2] of Decimal)
    var
        jmcPostedLine: Record "Posted Assembly Line";
        jmcResource: Record Resource;
        jmcBusiness: Code[20];
        jmcItemNo: Code[20];
        jmcEffectiveDate: Date;
        jmcAmount: Decimal;
    begin
        if not JMCSelectedAssemblies.ContainsKey(jmcPostedHeader."No.") then
            exit;
        jmcItemNo := JMCSelectedAssemblyItems.Get(jmcPostedHeader."No.");
        jmcEffectiveDate := JMCSelectedAssemblies.Get(jmcPostedHeader."No.");
        jmcBusiness := JMCSelectedAssemblyBusinesses.Get(jmcPostedHeader."No.");
        jmcPostedLine.SetRange("Document No.", jmcPostedHeader."No.");
        jmcPostedLine.SetRange(Type, jmcPostedLine.Type::Resource);
        if jmcPostedLine.FindSet() then
            repeat
                jmcResource.Get(jmcPostedLine."No.");
                if jmcResource.Type = jmcResource.Type::Person then
                    if jmcPostedLine."Cost Amount" <> 0 then begin
                        jmcAmount := RoundAmount(jmcPostedLine."Cost Amount");
                        jmcDirect[BusinessIndex(jmcBusiness)] += jmcAmount;
                        if JMCItemDirectPersonnel.ContainsKey(jmcItemNo) then
                            JMCItemDirectPersonnel.Set(jmcItemNo, JMCItemDirectPersonnel.Get(jmcItemNo) + jmcAmount)
                        else
                            JMCItemDirectPersonnel.Add(jmcItemNo, jmcAmount);
                        JMCDetail.AddPersonnelSource(Database::"Posted Assembly Line", jmcPostedLine."Line No.", jmcPostedHeader."Posting Date", jmcPostedHeader."No.", jmcResource."No.", jmcPostedLine.Description, jmcBusiness, jmcAmount, jmcPostedLine.Quantity, jmcEffectiveDate);
                    end;
            until jmcPostedLine.Next() = 0;
    end;

    local procedure ReadEventResources(var jmcCostModel: Record "JMC Cost Model"; jmcStartingDate: Date; jmcEndingDate: Date; var jmcDirect: array[2] of Decimal)
    var
        jmcEvent: Record Evento;
        jmcAssignment: Record "Asignacion Recursos Eventos";
        jmcResource: Record Resource;
        jmcAmount: Decimal;
    begin
        jmcEvent.SetRange("Fecha Evento", jmcStartingDate, jmcEndingDate);
        jmcEvent.SetFilter(Estado, '%1|%2', jmcEvent.Estado::Realizado, jmcEvent.Estado::Rechazado);
        jmcAssignment.SetFilter("Codigo Recurso", '<>%1', '');
        if jmcEvent.FindSet() then
            repeat
                jmcAssignment.SetRange("Codigo Evento", jmcEvent."Codigo Evento");
                if jmcAssignment.FindSet() then
                    repeat
                        jmcResource.Get(jmcAssignment."Codigo Recurso");
                        jmcAmount := RoundAmount(jmcAssignment.Cantidad * jmcAssignment."Coste Unitario");
                        if jmcAmount <> 0 then
                            case jmcResource.Type of
                                jmcResource.Type::Person:
                                    begin
                                        jmcDirect[1] += jmcAmount;
                                        JMCDetail.AddPersonnelSource(Database::"Asignacion Recursos Eventos", jmcAssignment."Linea Recurso Evento", jmcEvent."Fecha Evento", jmcEvent."Codigo Evento", jmcResource."No.", jmcAssignment.Descripcion, 'CATERING', jmcAmount, jmcAssignment.Cantidad, jmcEvent."Fecha Evento");
                                    end;
                                jmcResource.Type::Machine:
                                    begin
                                        jmcCostModel."JMC Catering Production Cost" += jmcAmount;
                                        JMCDetail.AddEventMachine(jmcEvent, jmcAssignment, jmcAmount);
                                    end;
                            end;
                    until jmcAssignment.Next() = 0;
            until jmcEvent.Next() = 0;
    end;

    local procedure LoadLines(jmcModelCode: Code[20])
    var
        jmcLine: Record "JMC Cost Model Line";
        jmcNoItemsErr: Label 'There are no products with assembly output in the selected period to include in the cost model.', Comment = 'ESP="No hay productos con salida de ensamblado en el periodo seleccionado para incluir en el modelo de costes."';
    begin
        jmcLine.LockTable();
        jmcLine.SetRange("JMC Model Code", jmcModelCode);
        if not jmcLine.FindSet() then
            Error(jmcNoItemsErr);
        repeat
            JMCTempLines := jmcLine;
            JMCTempLines.Insert(false);
        until jmcLine.Next() = 0;
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure SynchronizeProducts(jmcModelCode: Code[20]; jmcStartingDate: Date; jmcEndingDate: Date)
    var
        jmcModel: Record "JMC Cost Model";
        jmcLine: Record "JMC Cost Model Line";
        jmcItem: Record Item;
        jmcItemNo: Code[20];
        jmcLastLineNo: Integer;
        jmcMethod: Enum "JMC Cost Allocation Method";
    begin
        ReadSalesQuantities(jmcStartingDate, jmcEndingDate);
        jmcModel.LockTable();
        jmcModel.Get(jmcModelCode);
        jmcLine.LockTable();
        jmcLine.SetRange("JMC Model Code", jmcModelCode);
        // Removes rows of the retired recipe calculation; the model only calculates against products.
        jmcLine.SetFilter("JMC Allocation Method", '<>%1', jmcMethod::Sales);
        jmcLine.DeleteAll(true);
        jmcLine.SetRange("JMC Allocation Method");
        if jmcLine.FindSet(true) then
            repeat
                if not JMCProductionQuantities.ContainsKey(jmcLine."JMC Item No.") then
                    jmcLine.Delete(true)
                else
                    if not jmcItem.Get(jmcLine."JMC Item No.") then
                        jmcLine.Delete(true)
                    else
                        if jmcItem.Blocked then
                            jmcLine.Delete(true);
            until jmcLine.Next() = 0;
        if jmcLine.FindLast() then
            jmcLastLineNo := jmcLine."JMC Line No.";
        if jmcLine.FindSet(true) then
            repeat
                jmcItem.Get(jmcLine."JMC Item No.");
                if jmcLine."JMC Unit of Measure Code" <> jmcItem."Base Unit of Measure" then
                    jmcLine.Delete(true);
            until jmcLine.Next() = 0;
        foreach jmcItemNo in JMCProductionQuantities.Keys do begin
            jmcItem.Get(jmcItemNo);
            if not jmcItem.Blocked then begin
                jmcItem.TestField("Base Unit of Measure");
                EnsureLine(jmcModelCode, jmcItem, jmcItem."Base Unit of Measure", jmcMethod::Sales, jmcLastLineNo);
            end;
        end;
    end;

    local procedure ReadSalesQuantities(jmcStartingDate: Date; jmcEndingDate: Date)
    var
        jmcEntry: Record "Item Ledger Entry";
    begin
        jmcEntry.SetRange("Entry Type", jmcEntry."Entry Type"::Sale);
        jmcEntry.SetRange("Posting Date", jmcStartingDate, jmcEndingDate);
        jmcEntry.SetFilter(Quantity, '<>%1', 0);
        jmcEntry.SetLoadFields("Item No.", Quantity);
        if jmcEntry.FindSet() then
            repeat
                if JMCSalesBaseTotals.ContainsKey(jmcEntry."Item No.") then
                    JMCSalesBaseTotals.Set(jmcEntry."Item No.", JMCSalesBaseTotals.Get(jmcEntry."Item No.") - jmcEntry.Quantity)
                else
                    JMCSalesBaseTotals.Add(jmcEntry."Item No.", -jmcEntry.Quantity);
            until jmcEntry.Next() = 0;
    end;

    local procedure EnsureLine(jmcModelCode: Code[20]; jmcItem: Record Item; jmcUnitCode: Code[10]; jmcMethod: Enum "JMC Cost Allocation Method"; var jmcLastLineNo: Integer)
    var
        jmcLine: Record "JMC Cost Model Line";
    begin
        jmcLine.SetRange("JMC Model Code", jmcModelCode);
        jmcLine.SetRange("JMC Item No.", jmcItem."No.");
        jmcLine.SetRange("JMC Allocation Method", jmcMethod);
        jmcLine.SetRange("JMC Unit of Measure Code", jmcUnitCode);
        if not jmcLine.IsEmpty() then
            exit;
        jmcLine.Reset();
        jmcLine.Init();
        jmcLastLineNo += 10000;
        jmcLine."JMC Model Code" := jmcModelCode;
        jmcLine."JMC Line No." := jmcLastLineNo;
        jmcLine."JMC Item No." := jmcItem."No.";
        jmcLine."JMC Item Description" := jmcItem.Description;
        jmcLine."JMC Unit of Measure Code" := jmcUnitCode;
        jmcLine."JMC Allocation Method" := jmcMethod;
        jmcLine.Insert(true);
    end;

    local procedure PrepareBases()
    begin
        JMCTempLines.Reset();
        JMCTempLines.FindSet();
        repeat
            PrepareLine();
            JMCTempLines."JMC Source Calculation Issue" := JMCTempLines."JMC Calculation Issue";
            JMCTempLines."JMC Production Inputs Ready" := true;
            SetProductionEligibility();
            JMCTempLines.Modify(false);
        until JMCTempLines.Next() = 0;
        BuildBases();
    end;

    local procedure PrepareLine()
    var
        jmcItem: Record Item;
        jmcStructureRecipes: Codeunit "JMC Structure Recipe Costs";
        jmcStructurePercentage: Boolean;
        jmcStructureValue: Decimal;
        jmcNegativeC01Lbl: Label 'The recipe structure cost C01 cannot be negative.', Comment = 'ESP="El coste de estructura C01 de la receta no puede ser negativo."';
        jmcMissingC01Lbl: Label 'The recipe is missing structure cost C01.', Comment = 'ESP="Falta el coste de estructura C01 en la receta."';
        jmcBusinessIssueLbl: Label 'The item''s business could not be identified.', Comment = 'ESP="No se ha podido identificar el negocio del producto."';
        jmcUnitIssueLbl: Label 'Review the item quantities and unit of measure.', Comment = 'ESP="Revise las cantidades y la unidad de medida del producto."';
    begin
        Clear(JMCTempLines."JMC Calculation Issue");
        JMCTempLines."JMC Allocation Eligible" := false;
        JMCTempLines."JMC Recipe BOM Cost" := 0;
        JMCTempLines."JMC Net Sales Quantity" := 0;
        JMCTempLines."JMC Net Sales Base Qty." := 0;
        JMCTempLines."JMC Applied Priority Factor" := 0;
        JMCTempLines."JMC Assigned Industrial Cost" := 0;
        JMCTempLines."JMC Assigned Management Cost" := 0;
        JMCTempLines."JMC Assigned Personnel Cost" := 0;
        JMCTempLines."JMC Direct Assembly Personnel" := 0;
        JMCTempLines."JMC Recipe C01 Cost Type" := JMCTempLines."JMC Recipe C01 Cost Type"::Amount;
        JMCTempLines."JMC Actual Production Cost Base" := 0;
        JMCTempLines."JMC Business Line" := '';
        JMCTempLines."JMC Industrial Cost" := 0;
        JMCTempLines."JMC Management Cost" := 0;
        JMCTempLines."JMC Personnel Cost" := 0;
        JMCTempLines."JMC Cost Value Type" := JMCTempLines."JMC Cost Value Type"::Amount;
        JMCTempLines."JMC Final Cost" := 0;
        JMCTempLines."JMC Cost Difference" := 0;
        JMCTempLines."JMC Manual Totals Ready" := false;
        JMCTempLines."JMC Structure Totals Ready" := false;
        jmcItem.Get(JMCTempLines."JMC Item No.");
        JMCTempLines."JMC Item Description" := jmcItem.Description;
        JMCTempLines."JMC Actual Production Qty." := 0;
        JMCTempLines."JMC Production Unit Factor" := 1;
        if JMCSalesBaseTotals.ContainsKey(jmcItem."No.") then begin
            JMCTempLines."JMC Net Sales Quantity" := JMCSalesBaseTotals.Get(jmcItem."No.");
            JMCTempLines."JMC Net Sales Base Qty." := JMCTempLines."JMC Net Sales Quantity";
        end;
        if JMCProductionQuantities.ContainsKey(jmcItem."No.") then
            JMCTempLines."JMC Actual Production Qty." := JMCProductionQuantities.Get(jmcItem."No.");
        if JMCProductionCostBases.ContainsKey(jmcItem."No.") then
            JMCTempLines."JMC Actual Production Cost Base" := JMCProductionCostBases.Get(jmcItem."No.");
        if JMCProductionBusinesses.ContainsKey(jmcItem."No.") then
            JMCTempLines."JMC Business Line" := JMCProductionBusinesses.Get(jmcItem."No.");
        if JMCItemDirectPersonnel.ContainsKey(jmcItem."No.") then
            JMCTempLines."JMC Direct Assembly Personnel" := JMCItemDirectPersonnel.Get(jmcItem."No.");
        if not jmcStructureRecipes.GetStructureCost(jmcItem."No.", jmcStructurePercentage, jmcStructureValue) then begin
            JMCTempLines."JMC Calculation Issue" := jmcMissingC01Lbl;
            exit;
        end;
        if jmcStructurePercentage then
            JMCTempLines."JMC Recipe C01 Cost Type" := JMCTempLines."JMC Recipe C01 Cost Type"::Percentage;
        if jmcStructureValue < 0 then begin
            JMCTempLines."JMC Calculation Issue" := jmcNegativeC01Lbl;
            exit;
        end;
        if not JMCRecipeCosts.ContainsKey(jmcItem."No.") then
            ReadItemRecipe(jmcItem);
        if JMCTempLines."JMC Unit of Measure Code" = jmcItem."Base Unit of Measure" then
            JMCTempLines."JMC Recipe BOM Cost" := JMCRecipeCosts.Get(jmcItem."No.");
        if (JMCTempLines."JMC Unit of Measure Code" = '') or (JMCTempLines."JMC Production Unit Factor" <= 0) then begin
            JMCTempLines."JMC Calculation Issue" := jmcUnitIssueLbl;
            exit;
        end;
        JMCTempLines."JMC Recipe BOM Cost" := JMCRecipeCosts.Get(jmcItem."No.") * JMCTempLines."JMC Production Unit Factor";
        if JMCTempLines."JMC Business Line" = '' then begin
            JMCTempLines."JMC Calculation Issue" := jmcBusinessIssueLbl;
            exit;
        end;
        if JMCItemIssues.Get(jmcItem."No.") <> '' then begin
            JMCTempLines."JMC Calculation Issue" := JMCItemIssues.Get(jmcItem."No.");
            exit;
        end;
        // Store recipe percentages as rounded euro amounts using the saved recipe cost as the base.
        if jmcStructurePercentage then
            JMCTempLines."JMC Final Cost" := ConvertPercentageToAmount(jmcStructureValue, JMCTempLines."JMC Recipe BOM Cost")
        else
            JMCTempLines."JMC Final Cost" := RoundAmount(jmcStructureValue * JMCTempLines."JMC Production Unit Factor");
        JMCTempLines."JMC Allocation Eligible" := true;
    end;

    local procedure SetProductionEligibility()
    var
        jmcNoProductionLbl: Label 'Production quantity must be positive to allocate costs.', Comment = 'ESP="La cantidad de fabricación debe ser positiva para repartir costes."';
    begin
        JMCTempLines."JMC Assigned Industrial Cost" := 0;
        JMCTempLines."JMC Assigned Management Cost" := 0;
        JMCTempLines."JMC Assigned Personnel Cost" := 0;
        JMCTempLines."JMC Industrial Cost" := 0;
        JMCTempLines."JMC Management Cost" := 0;
        JMCTempLines."JMC Personnel Cost" := 0;
        JMCTempLines."JMC Allocation Eligible" := JMCTempLines."JMC Calculation Issue" = '';
        if JMCTempLines."JMC Allocation Eligible" and (JMCTempLines."JMC Actual Production Qty." <= 0) then begin
            JMCTempLines."JMC Calculation Issue" := jmcNoProductionLbl;
            JMCTempLines."JMC Allocation Eligible" := false;
        end;
    end;

    local procedure BuildBases()
    var
        jmcBusiness: Integer;
    begin
        JMCTempLines.Reset();
        JMCTempLines.FindSet();
        repeat
            if JMCTempLines."JMC Allocation Eligible" then begin
                jmcBusiness := BusinessIndex(JMCTempLines."JMC Business Line");
                JMCBases[jmcBusiness] += JMCTempLines."JMC Actual Production Cost Base";
                JMCBusinessQuantityBases[jmcBusiness] += JMCTempLines."JMC Actual Production Qty." * JMCTempLines."JMC Production Unit Factor";
            end;
        until JMCTempLines.Next() = 0;
    end;

    local procedure ReadItemRecipe(var jmcItem: Record Item)
    var
        jmcRecipeCost: Decimal;
        jmcIssue: Text[250];
    begin
        jmcRecipeCost := ReadRecipeCost(jmcItem, jmcIssue);
        JMCRecipeCosts.Add(jmcItem."No.", jmcRecipeCost);
        JMCItemIssues.Add(jmcItem."No.", jmcIssue);
    end;

    local procedure ReadRecipeCost(var jmcItem: Record Item; var jmcIssue: Text[250]): Decimal
    var
        jmcBOM: Record "BOM Component";
        jmcUnit: Record "Item Unit of Measure";
        jmcComponent: Record Item;
        jmcResource: Record Resource;
        jmcAssemblyInfo: Codeunit AlxiaAssemblyInfoManagement;
        jmcRecipeCost: Decimal;
        jmcRecipeErr: Label 'The recipe for item %1 does not have a valid cost.', Comment = 'ESP="La receta del producto %1 no tiene un coste válido."';
        jmcBaseIssueLbl: Label 'Review the item base unit of measure.', Comment = 'ESP="Revise la unidad de medida base del producto."';
        jmcBOMIssueLbl: Label 'Review recipe component %1.', Comment = 'ESP="Revise el componente %1 de la receta."';
    begin
        if not jmcUnit.Get(jmcItem."No.", jmcItem."Base Unit of Measure") then begin
            jmcIssue := jmcBaseIssueLbl;
            exit(0);
        end;
        if (jmcItem."Base Unit of Measure" = '') or (jmcUnit."Qty. per Unit of Measure" <> 1) then begin
            jmcIssue := jmcBaseIssueLbl;
            exit(0);
        end;
        jmcBOM.SetRange("Parent Item No.", jmcItem."No.");
        jmcBOM.SetRange(Maquila, false);
        if jmcBOM.FindSet() then
            repeat
                case jmcBOM.Type of
                    jmcBOM.Type::Item:
                        begin
                            if not jmcComponent.Get(jmcBOM."No.") then begin
                                jmcIssue := StrSubstNo(jmcBOMIssueLbl, jmcBOM."No.");
                                exit(0);
                            end;
                            if not jmcUnit.Get(jmcBOM."No.", jmcBOM."Unit of Measure Code") then begin
                                jmcIssue := StrSubstNo(jmcBOMIssueLbl, jmcBOM."No.");
                                exit(0);
                            end;
                            if (jmcBOM."Unit of Measure Code" = '') or (jmcUnit."Qty. per Unit of Measure" <= 0) then begin
                                jmcIssue := StrSubstNo(jmcBOMIssueLbl, jmcBOM."No.");
                                exit(0);
                            end;
                        end;
                    jmcBOM.Type::Resource:
                        if not jmcResource.Get(jmcBOM."No.") then begin
                            jmcIssue := StrSubstNo(jmcBOMIssueLbl, jmcBOM."No.");
                            exit(0);
                        end;
                end;
            until jmcBOM.Next() = 0;
        jmcRecipeCost := RoundAmount(jmcAssemblyInfo.CalcItemCosteCalculado(jmcItem, true));
        if jmcRecipeCost <= 0 then begin
            jmcIssue := StrSubstNo(jmcRecipeErr, jmcItem."No.");
            exit(0);
        end;
        exit(jmcRecipeCost);
    end;

    local procedure AllocateFunds(var jmcCostModel: Record "JMC Cost Model")
    var
        jmcFunds: array[2, 2] of Decimal;
        jmcTotalIndustrial: Decimal;
        jmcTotalManagement: Decimal;
        jmcCateringStructure: Decimal;
        jmcBusiness: Integer;
    begin
        jmcTotalIndustrial := jmcCostModel."JMC Fixed Industrial Fund";
        jmcTotalManagement := jmcCostModel."JMC Fixed Management Fund";
        jmcFunds[1, 1] := RoundAmount(jmcTotalIndustrial * jmcCostModel."JMC Catering Resource Pct." / 100);
        jmcFunds[2, 1] := jmcTotalIndustrial - jmcFunds[1, 1];
        // Personnel is allocated separately below and must not enter the management fund.
        jmcCateringStructure := jmcCostModel."JMC Catering Allocation" - jmcCostModel."JMC Catering Resource Allocation";
        jmcFunds[1, 2] := jmcCateringStructure - jmcFunds[1, 1];
        jmcFunds[2, 2] := jmcTotalManagement - jmcFunds[1, 2];
        JMCDetail.AddBusinessFund(1, 1, jmcTotalIndustrial, jmcCostModel."JMC Catering Resource Pct.", 'A * B / 100', jmcTotalIndustrial * jmcCostModel."JMC Catering Resource Pct." / 100, jmcFunds[1, 1]);
        JMCDetail.AddBusinessFund(2, 1, jmcTotalIndustrial, jmcFunds[1, 1], 'A - B', jmcFunds[2, 1], jmcFunds[2, 1]);
        JMCDetail.AddBusinessFund(1, 2, jmcCateringStructure, jmcFunds[1, 1], 'A - B', jmcFunds[1, 2], jmcFunds[1, 2]);
        JMCDetail.AddBusinessFund(2, 2, jmcTotalManagement, jmcFunds[1, 2], 'A - B', jmcFunds[2, 2], jmcFunds[2, 2]);
        for jmcBusiness := 1 to 2 do begin
            if JMCBases[jmcBusiness] <= 0 then begin
                JMCDetail.AddPending(jmcBusiness, jmcFunds[jmcBusiness, 1], jmcFunds[jmcBusiness, 2]);
                JMCPendingFunds[1] += jmcFunds[jmcBusiness, 1];
                JMCPendingFunds[2] += jmcFunds[jmcBusiness, 2];
            end;
            AllocateLines(jmcBusiness, jmcFunds[jmcBusiness, 1], jmcFunds[jmcBusiness, 2]);
        end;
        jmcCostModel."JMC Sales Pending Industrial" := JMCPendingFunds[1];
        jmcCostModel."JMC Sales Pending Management" := JMCPendingFunds[2];
        AllocateResourceCosts(jmcCostModel);
    end;

    local procedure AllocateResourceCosts(var jmcCostModel: Record "JMC Cost Model")
    var
        jmcResourceFunds: array[2] of Decimal;
        jmcBusiness: Integer;
        jmcPending: Decimal;
    begin
        jmcResourceFunds[1] := jmcCostModel."JMC Catering Resource Allocation";
        jmcResourceFunds[2] := jmcCostModel."JMC Industry Resource Allocation";
        jmcCostModel."JMC Resource Cost Pending" := 0;
        JMCDetail.AddPersonnelBusinessFund(1, jmcCostModel."JMC Fixed Resource Cost", jmcCostModel."JMC Catering Resource Pct.", jmcCostModel."JMC Catering Resource Allocation");
        JMCDetail.AddPersonnelBusinessFund(2, jmcCostModel."JMC Fixed Resource Cost", jmcCostModel."JMC Catering Resource Pct.", jmcCostModel."JMC Industry Resource Allocation");
        for jmcBusiness := 1 to 2 do
            if jmcResourceFunds[jmcBusiness] <> 0 then
                if JMCBusinessQuantityBases[jmcBusiness] > 0 then
                    AllocateResourceLines(jmcBusiness, jmcResourceFunds[jmcBusiness])
                else begin
                    jmcPending += jmcResourceFunds[jmcBusiness];
                    JMCDetail.AddResourcePending(jmcBusiness, jmcResourceFunds[jmcBusiness]);
                end;
        jmcCostModel."JMC Resource Cost Pending" := jmcPending;
    end;

    local procedure AllocateResourceLines(jmcBusiness: Integer; jmcResourceFund: Decimal)
    var
        jmcRemaining: Decimal;
        jmcWeight: Decimal;
        jmcAssigned: Decimal;
        jmcCount: Integer;
    begin
        JMCTempLines.Reset();
        JMCTempLines.SetRange("JMC Allocation Eligible", true);
        JMCTempLines.SetRange("JMC Allocation Method", JMCTempLines."JMC Allocation Method"::Sales);
        JMCTempLines.SetRange("JMC Business Line", BusinessCode(jmcBusiness));
        jmcCount := JMCTempLines.Count();
        jmcRemaining := jmcResourceFund;
        if JMCTempLines.FindSet() then
            repeat
                jmcWeight := JMCTempLines."JMC Actual Production Qty." * JMCTempLines."JMC Production Unit Factor";
                if jmcCount = 1 then
                    jmcAssigned := jmcRemaining
                else begin
                    jmcAssigned := RoundAmount(jmcResourceFund * jmcWeight / JMCBusinessQuantityBases[jmcBusiness]);
                    jmcAssigned := Minimum(jmcAssigned, jmcRemaining);
                end;
                JMCTempLines."JMC Assigned Personnel Cost" := jmcAssigned;
                JMCTempLines."JMC Personnel Cost" := RoundAmount(jmcAssigned / JMCTempLines."JMC Actual Production Qty.");
                JMCDetail.AddResourceAllocation(JMCTempLines, jmcBusiness, jmcWeight, JMCBusinessQuantityBases[jmcBusiness], jmcResourceFund, jmcAssigned);
                JMCTempLines.Modify(false);
                jmcRemaining -= jmcAssigned;
                jmcCount -= 1;
            until JMCTempLines.Next() = 0;
    end;

    local procedure AllocateLines(jmcBusiness: Integer; jmcIndustrialFund: Decimal; jmcManagementFund: Decimal)
    var
        jmcWeight: Decimal;
        jmcRemainingIndustrial: Decimal;
        jmcRemainingManagement: Decimal;
        jmcIndustrial: Decimal;
        jmcManagement: Decimal;
        jmcPositiveLineCount: Integer;
    begin
        JMCTempLines.Reset();
        JMCTempLines.SetRange("JMC Allocation Eligible", true);
        JMCTempLines.SetRange("JMC Allocation Method", JMCTempLines."JMC Allocation Method"::Sales);
        JMCTempLines.SetRange("JMC Business Line", BusinessCode(jmcBusiness));
        JMCTempLines.SetFilter("JMC Actual Production Cost Base", '>%1', 0);
        jmcPositiveLineCount := JMCTempLines.Count();
        JMCTempLines.SetRange("JMC Actual Production Cost Base");
        jmcRemainingIndustrial := jmcIndustrialFund;
        jmcRemainingManagement := jmcManagementFund;
        if JMCTempLines.FindSet() then
            repeat
                jmcWeight := JMCTempLines."JMC Actual Production Cost Base";
                if jmcWeight > 0 then begin
                    if jmcPositiveLineCount = 1 then begin
                        jmcIndustrial := jmcRemainingIndustrial;
                        jmcManagement := jmcRemainingManagement;
                    end else begin
                        jmcIndustrial := RoundAmount(jmcIndustrialFund * jmcWeight / JMCBases[jmcBusiness]);
                        jmcManagement := RoundAmount(jmcManagementFund * jmcWeight / JMCBases[jmcBusiness]);
                        jmcIndustrial := Minimum(jmcIndustrial, jmcRemainingIndustrial);
                        jmcManagement := Minimum(jmcManagement, jmcRemainingManagement);
                    end;
                    jmcRemainingIndustrial -= jmcIndustrial;
                    jmcRemainingManagement -= jmcManagement;
                    jmcPositiveLineCount -= 1;
                end else begin
                    jmcIndustrial := 0;
                    jmcManagement := 0;
                end;
                JMCTempLines."JMC Assigned Industrial Cost" := jmcIndustrial;
                JMCTempLines."JMC Assigned Management Cost" := jmcManagement;
                JMCTempLines."JMC Industrial Cost" := RoundAmount(jmcIndustrial / JMCTempLines."JMC Actual Production Qty.");
                JMCTempLines."JMC Management Cost" := RoundAmount(jmcManagement / JMCTempLines."JMC Actual Production Qty.");
                JMCDetail.AddAllocation(
                    JMCTempLines, jmcBusiness, jmcWeight, JMCBases[jmcBusiness],
                    jmcIndustrialFund, jmcManagementFund, JMCRecipeCosts.Get(JMCTempLines."JMC Item No."));
                JMCTempLines.Modify(false);
            until JMCTempLines.Next() = 0;
    end;

    local procedure RoundAmount(jmcAmount: Decimal): Decimal
    begin
        exit(Round(jmcAmount, 0.01));
    end;

    local procedure ConvertPercentageToAmount(jmcPercentage: Decimal; jmcRecipeCost: Decimal): Decimal
    begin
        exit(RoundAmount(jmcPercentage * jmcRecipeCost / 100));
    end;

    local procedure SaveResults(var jmcCostModel: Record "JMC Cost Model"; jmcStartingDate: Date; jmcEndingDate: Date; jmcAccountFilter: Text[250])
    var
        jmcLine: Record "JMC Cost Model Line";
    begin
        jmcCostModel."JMC Calculation Current" := false;
        jmcCostModel.Modify(false);
        JMCTempLines.Reset();
        if JMCTempLines.FindSet() then
            repeat
                if not JMCTempLines."JMC Allocation Eligible" then
                    JMCDetail.AddAllocation(
                        JMCTempLines, BusinessIndex(JMCTempLines."JMC Business Line"), 0, 0, 0, 0, 0);
                JMCTempLines.ResetFinalTotals();
                if jmcLine.Get(JMCTempLines."JMC Model Code", JMCTempLines."JMC Line No.") then begin
                    jmcLine.TransferFields(JMCTempLines, false);
                    jmcLine.Modify(true);
                end else begin
                    jmcLine.Init();
                    jmcLine.TransferFields(JMCTempLines);
                    jmcLine.Insert(true);
                end;
            until JMCTempLines.Next() = 0;
        jmcCostModel."JMC Starting Date" := jmcStartingDate;
        jmcCostModel."JMC Ending Date" := jmcEndingDate;
        jmcCostModel."JMC Account Filter" := jmcAccountFilter;
        jmcCostModel."JMC Calculated At" := CurrentDateTime();
        jmcCostModel."JMC Calculation Current" := true;
        jmcCostModel.Modify(false);
    end;

    local procedure BusinessIndex(jmcBusiness: Code[20]): Integer
    var
        jmcBusinessErr: Label 'LINEA value %1 is not CATERING or ALIMENTACION.', Comment = 'ESP="El valor de LINEA %1 no es CATERING ni ALIMENTACION."';
    begin
        case jmcBusiness of
            'CATERING':
                exit(1);
            'ALIMENTACION':
                exit(2);
            else
                Error(jmcBusinessErr, jmcBusiness);
        end;
    end;

    local procedure BusinessCode(jmcBusiness: Integer): Code[20]
    var
        jmcBusinessErr: Label 'The business index must be 1 for CATERING or 2 for ALIMENTACION.', Comment = 'ESP="El índice de negocio debe ser 1 para CATERING o 2 para ALIMENTACION."';
    begin
        case jmcBusiness of
            1:
                exit('CATERING');
            2:
                exit('ALIMENTACION');
            else
                Error(jmcBusinessErr);
        end;
    end;

    local procedure Minimum(jmcFirst: Decimal; jmcSecond: Decimal): Decimal
    begin
        if jmcFirst < jmcSecond then
            exit(jmcFirst);
        exit(jmcSecond);
    end;

    var
        JMCTempLines: Record "JMC Cost Model Line" temporary;
        JMCDetail: Codeunit "JMC Cost Calculation Detail";
        JMCRecipeCosts: Dictionary of [Code[20], Decimal];
        JMCItemIssues: Dictionary of [Code[20], Text];
        JMCProductionQuantities: Dictionary of [Code[20], Decimal];
        JMCProductionCostBases: Dictionary of [Code[20], Decimal];
        JMCProductionBusinesses: Dictionary of [Code[20], Code[20]];
        JMCSelectedAssemblies: Dictionary of [Code[20], Date];
        JMCSelectedAssemblyBusinesses: Dictionary of [Code[20], Code[20]];
        JMCSelectedAssemblyItems: Dictionary of [Code[20], Code[20]];
        JMCEventDates: Dictionary of [Code[20], Date];
        JMCInvoiceServiceDates: Dictionary of [Code[20], Date];
        JMCCheckedPayrollImports: Dictionary of [Integer, Boolean];
        JMCPayrollAccounts: Dictionary of [Code[20], Boolean];
        JMCPositiveFixedPersonnelBeforeDeduction: Boolean;
        JMCItemDirectPersonnel: Dictionary of [Code[20], Decimal];
        JMCSalesBaseTotals: Dictionary of [Code[20], Decimal];
        JMCBases: array[2] of Decimal;
        JMCBusinessQuantityBases: array[2] of Decimal;
        JMCPendingFunds: array[2] of Decimal;
}
