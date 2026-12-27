codeunit 53107 "JMC Structure Recipe Costs"
{
    trigger OnRun()
    var
        jmcEmail: Codeunit Email;
        jmcEmailMessage: Codeunit "Email Message";
        jmcBody: TextBuilder;
        jmcRecipients: List of [Text];
        jmcParts: List of [Text];
        jmcAddress: Text;
        jmcItem: Text;
        jmcSubjectLbl: Label 'Applied structure costs: %1', Comment = 'ESP="Costes de estructura aplicados: %1"';
        jmcBodyLbl: Label 'The structure cost C01 was changed for the following products:', Comment = 'ESP="Se ha modificado el coste de estructura C01 de los siguientes productos:"';
        jmcNoRecipientsErr: Label 'No notification email recipients were provided.', Comment = 'ESP="No se han indicado destinatarios para la notificación por email."';
        jmcSendErr: Label 'Business Central could not confirm that the email was sent. Check the email configuration and outbox.', Comment = 'ESP="Business Central no ha podido confirmar el envío del email. Revise la configuración de correo y la bandeja de salida."';
    begin
        jmcParts := JMCNotificationRecipients.Split(';');
        foreach jmcAddress in jmcParts do begin
            jmcAddress := DelChr(jmcAddress, '<>', ' ');
            if jmcAddress <> '' then
                jmcRecipients.Add(jmcAddress);
        end;
        if jmcRecipients.Count() = 0 then
            Error(jmcNoRecipientsErr);
        jmcBody.AppendLine(jmcBodyLbl);
        jmcBody.AppendLine();
        foreach jmcItem in JMCNotificationItems do
            jmcBody.AppendLine(jmcItem);
        jmcEmailMessage.Create(jmcRecipients, StrSubstNo(jmcSubjectLbl, JMCNotificationGroup), jmcBody.ToText(), false);
        if not jmcEmail.Send(jmcEmailMessage, Enum::"Email Scenario"::Default) then
            Error(jmcSendErr);
    end;

    procedure SetNotification(jmcRecipients: Text; jmcGroup: Text; jmcItems: List of [Text])
    begin
        JMCNotificationRecipients := jmcRecipients;
        JMCNotificationGroup := jmcGroup;
        JMCNotificationItems := jmcItems;
    end;

    procedure GetStructureCost(jmcItemNo: Code[20]; var jmcPercentage: Boolean; var jmcValue: Decimal): Boolean
    var
        jmcCost: Record "BOM Aditional Cost";
    begin
        if not jmcCost.Get(jmcItemNo, 0, 'C01') then
            exit(false);
        jmcPercentage := jmcCost."Type Coste" = jmcCost."Type Coste"::"%";
        jmcValue := jmcCost.Value;
        exit(true);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    procedure CreateMissingStructureCosts(var jmcCreated: Integer; var jmcExisting: Integer)
    var
        jmcItem: Record Item;
        jmcCost: Record "BOM Aditional Cost";
        jmcDescriptionLbl: Label 'Structure', Comment = 'ESP="Estructura"';
    begin
        jmcCreated := 0;
        jmcExisting := 0;
        jmcCost.LockTable();
        jmcItem.SetRange("Assembly BOM", true);
        if jmcItem.FindSet() then
            repeat
                if CopyStr(jmcItem."No.", 1, 2) <> 'PI' then
                    if jmcCost.Get(jmcItem."No.", 0, 'C01') then
                        jmcExisting += 1
                    else begin
                        jmcCost.Init();
                        jmcCost.Validate("Item No", jmcItem."No.");
                        jmcCost.Validate("BOM Version", 0);
                        jmcCost.Validate("No. Cost", 'C01');
                        jmcCost.Validate("Description Cost", jmcDescriptionLbl);
                        jmcCost.Validate("Type Coste", jmcCost."Type Coste"::Eur);
                        jmcCost.Validate(Value, 1);
                        // Batch maintenance preserves recipe status, as when applying model costs.
                        jmcCost.Insert(false);
                        jmcCreated += 1;
                    end;
            until jmcItem.Next() = 0;
    end;

    [CommitBehavior(CommitBehavior::Error)]
    procedure ClearIntermediateStructureCosts(var jmcChanged: Integer; var jmcAlreadyZero: Integer; var jmcMissingItems: Integer; var jmcFirstMissingItem: Code[20])
    var
        jmcModel: Record "JMC Cost Model";
        jmcLine: Record "JMC Cost Model Line";
        jmcCost: Record "BOM Aditional Cost";
        jmcHistory: Record "JMC C01 Cost History";
        jmcItem: Record Item;
    begin
        jmcChanged := 0;
        jmcAlreadyZero := 0;
        jmcMissingItems := 0;
        Clear(jmcFirstMissingItem);
        jmcModel.LockTable();
        jmcCost.LockTable();
        jmcCost.SetFilter("Item No", 'PI*');
        jmcCost.SetRange("BOM Version", 0);
        jmcCost.SetRange("No. Cost", 'C01');
        if jmcCost.FindSet(true) then
            repeat
                if not jmcItem.Get(jmcCost."Item No") then begin
                    jmcMissingItems += 1;
                    if jmcFirstMissingItem = '' then
                        jmcFirstMissingItem := jmcCost."Item No";
                end else if jmcCost.Value = 0 then
                    jmcAlreadyZero += 1
                else begin
                    jmcCost.Validate(Value, 0);
                    jmcCost.Modify(false);
                    ClearFixedHistory(jmcItem."No.");
                    Clear(jmcHistory);
                    jmcHistory.Init();
                    jmcHistory."JMC Item No." := jmcItem."No.";
                    jmcHistory."JMC Cost Value" := 0;
                    if jmcCost."Type Coste" = jmcCost."Type Coste"::"%" then
                        jmcHistory."JMC Cost Type" := jmcHistory."JMC Cost Type"::Percentage
                    else
                        jmcHistory."JMC Cost Type" := jmcHistory."JMC Cost Type"::Amount;
                    jmcHistory."JMC Applied At" := CurrentDateTime();
                    jmcHistory."JMC Applied By" := CopyStr(UserId(), 1, MaxStrLen(jmcHistory."JMC Applied By"));
                    jmcHistory."JMC Base Unit" := jmcItem."Base Unit of Measure";
                    jmcHistory."JMC Cost Fixed" := not jmcCost."Apply on all cost";
                    if jmcHistory."JMC Cost Fixed" then begin
                        jmcHistory."JMC Fixed At" := jmcHistory."JMC Applied At";
                        jmcHistory."JMC Fixed By" := jmcHistory."JMC Applied By";
                    end;
                    jmcHistory.Insert(true);
                    jmcChanged += 1;
                end;
            until jmcCost.Next() = 0;
        if jmcChanged > 0 then begin
            jmcModel.ModifyAll("JMC Calculation Current", false);
            jmcLine.ModifyAll("JMC Manual Totals Ready", false);
            jmcLine.ModifyAll("JMC Structure Totals Ready", false);
            jmcLine.ModifyAll("JMC Production Inputs Ready", false);
        end;
    end;

    procedure GetItemBusiness(jmcItemNo: Code[20]): Integer
    begin
        if CopyStr(jmcItemNo, 1, 3) = 'SER' then
            exit(2);
        case CopyStr(jmcItemNo, 1, 2) of
            'CA', 'MP', 'MA':
                exit(1);
            'PT', 'PI', 'PR':
                exit(2);
        end;
        exit(0);
    end;

    procedure GetBusinessItemFilter(jmcBusiness: Integer): Text
    var
        jmcBusinessErr: Label 'The selected business is not supported.', Comment = 'ESP="El negocio seleccionado no es compatible."';
    begin
        case jmcBusiness of
            1:
                exit('CA*|MP*|MA*');
            2:
                exit('PT*|PI*|PR*|SER*');
            else
                Error(jmcBusinessErr);
        end;
    end;

    [CommitBehavior(CommitBehavior::Error)]
    procedure ApplyModel(jmcModelCode: Code[20]; var jmcApplied: Integer; var jmcSkipped: Integer)
    var
        jmcUnchanged: Integer;
    begin
        ApplyModelWithCounts(jmcModelCode, jmcApplied, jmcUnchanged, jmcSkipped);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    procedure ApplyModelWithCounts(jmcModelCode: Code[20]; var jmcApplied: Integer; var jmcUnchanged: Integer; var jmcSkipped: Integer)
    begin
        ApplyModelForBusiness(jmcModelCode, Enum::"JMC Business Line Filter"::Both, jmcApplied, jmcUnchanged, jmcSkipped);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    procedure ApplyModelForBusiness(jmcModelCode: Code[20]; jmcBusiness: Enum "JMC Business Line Filter"; var jmcApplied: Integer; var jmcUnchanged: Integer; var jmcSkipped: Integer)
    var
        jmcChangedItems: List of [Text];
    begin
        ApplyModelForBusinessWithItems(jmcModelCode, jmcBusiness, jmcApplied, jmcUnchanged, jmcSkipped, jmcChangedItems);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    procedure ApplyModelForBusinessWithItems(jmcModelCode: Code[20]; jmcBusiness: Enum "JMC Business Line Filter"; var jmcApplied: Integer; var jmcUnchanged: Integer; var jmcSkipped: Integer; var jmcChangedItems: List of [Text])
    var
        jmcModel: Record "JMC Cost Model";
        jmcLine: Record "JMC Cost Model Line";
        jmcItem: Record Item;
        jmcDetail: Codeunit "JMC Cost Calculation Detail";
        jmcItems: Dictionary of [Code[20], Boolean];
        jmcRecalculateErr: Label 'Calculate all costs again before applying the model. The saved calculation must use the current method and each product must have one line in its current base unit.', Comment = 'ESP="Calcule todos los costes de nuevo antes de aplicar el modelo. El cálculo guardado debe usar el método actual y cada producto debe tener una línea en su unidad base actual."';
        jmcNoLinesErr: Label 'The model has no product lines to apply for the selected scope.', Comment = 'ESP="El modelo no tiene líneas de producto que aplicar para el ámbito seleccionado."';
        jmcBusinessErr: Label 'The selected business is not supported.', Comment = 'ESP="El negocio seleccionado no es compatible."';
    begin
        jmcApplied := 0;
        jmcUnchanged := 0;
        jmcSkipped := 0;
        Clear(jmcChangedItems);
        jmcModel.LockTable();
        jmcModel.Get(jmcModelCode);
        jmcModel.TestField("JMC Calculated At");
        if not jmcModel."JMC Personnel Sources Ready" or not jmcDetail.HasCentPrecision(jmcModelCode) or
           not jmcDetail.HasAllPersonnelSources(jmcModelCode) or
           not jmcDetail.HasPersonnelStructureTotals(jmcModelCode) or not jmcDetail.HasPayrollAccountExclusion(jmcModelCode)
        then
            Error(jmcRecalculateErr);
        jmcLine.LockTable();
        jmcLine.SetRange("JMC Model Code", jmcModelCode);
        case jmcBusiness of
            jmcBusiness::Catering:
                jmcLine.SetRange("JMC Business Line", 'CATERING');
            jmcBusiness::Industry:
                jmcLine.SetRange("JMC Business Line", 'ALIMENTACION');
            jmcBusiness::Both:
                ;
            else
                Error(jmcBusinessErr);
        end;
        if not jmcLine.FindSet() then
            Error(jmcNoLinesErr);
        repeat
            jmcItem.Get(jmcLine."JMC Item No.");
            if (jmcLine."JMC Allocation Method" <> jmcLine."JMC Allocation Method"::Sales) or
               (jmcLine."JMC Unit of Measure Code" <> jmcItem."Base Unit of Measure") or
               not (((jmcLine."JMC Business Line" = 'CATERING') and (CopyStr(jmcLine."JMC Item No.", 1, 2) = 'CA')) or
                    ((jmcLine."JMC Business Line" = 'ALIMENTACION') and (CopyStr(jmcLine."JMC Item No.", 1, 2) = 'PT'))) or
               jmcItems.ContainsKey(jmcLine."JMC Item No.")
            then
                Error(jmcRecalculateErr);
            jmcItems.Add(jmcLine."JMC Item No.", true);
        until jmcLine.Next() = 0;
        if jmcBusiness in [jmcBusiness::Both, jmcBusiness::Catering] then
            VerifyBusinessAllocation(jmcModelCode, jmcBusiness::Catering);
        if jmcBusiness in [jmcBusiness::Both, jmcBusiness::Industry] then
            VerifyBusinessAllocation(jmcModelCode, jmcBusiness::Industry);
        if jmcLine.FindSet() then
            repeat
                if not jmcLine."JMC Allocation Eligible" or (jmcLine."JMC Calculation Issue" <> '') then
                    jmcSkipped += 1
                else
                    if ApplyLineIfChanged(jmcLine) then begin
                        jmcChangedItems.Add(jmcLine."JMC Item No." + ' - ' + jmcLine."JMC Item Description");
                        jmcApplied += 1
                    end else
                        jmcUnchanged += 1;
            until jmcLine.Next() = 0;
    end;

    [CommitBehavior(CommitBehavior::Error)]
    procedure ApplyLine(jmcLine: Record "JMC Cost Model Line")
    var
        jmcModel: Record "JMC Cost Model";
        jmcPrefixErr: Label 'Only CA and PT products can receive structure costs.', Comment = 'ESP="Solo los productos CA y PT pueden recibir costes de estructura."';
    begin
        jmcModel.LockTable();
        jmcModel.Get(jmcLine."JMC Model Code");
        jmcLine.LockTable();
        jmcLine.Get(jmcLine."JMC Model Code", jmcLine."JMC Line No.");
        if CopyStr(jmcLine."JMC Item No.", 1, 2) = 'CA' then begin
            jmcLine.TestField("JMC Business Line", 'CATERING');
            VerifyBusinessAllocation(jmcLine."JMC Model Code", Enum::"JMC Business Line Filter"::Catering);
        end else if CopyStr(jmcLine."JMC Item No.", 1, 2) = 'PT' then begin
            jmcLine.TestField("JMC Business Line", 'ALIMENTACION');
            VerifyBusinessAllocation(jmcLine."JMC Model Code", Enum::"JMC Business Line Filter"::Industry);
        end else
            Error(jmcPrefixErr);
        ApplyLineIfChanged(jmcLine);
    end;

    procedure GetBusinessAllocationTotals(jmcModelCode: Code[20]; jmcBusiness: Enum "JMC Business Line Filter"; var jmcTarget: Decimal; var jmcProposed: Decimal)
    var
        jmcCalculated: Decimal;
        jmcAssigned: Decimal;
    begin
        GetBusinessAllocationAmounts(jmcModelCode, jmcBusiness, jmcTarget, jmcProposed, jmcCalculated, jmcAssigned);
    end;

    local procedure GetBusinessAllocationAmounts(jmcModelCode: Code[20]; jmcBusiness: Enum "JMC Business Line Filter"; var jmcTarget: Decimal; var jmcProposed: Decimal; var jmcCalculated: Decimal; var jmcAssigned: Decimal)
    var
        jmcModel: Record "JMC Cost Model";
        jmcLine: Record "JMC Cost Model Line";
        jmcAmount: Decimal;
        jmcBusinessErr: Label 'The selected business is not supported.', Comment = 'ESP="El negocio seleccionado no es compatible."';
    begin
        jmcModel.Get(jmcModelCode);
        jmcLine.SetRange("JMC Model Code", jmcModelCode);
        jmcLine.SetRange("JMC Allocation Method", jmcLine."JMC Allocation Method"::Sales);
        case jmcBusiness of
            jmcBusiness::Catering:
                begin
                    jmcTarget := jmcModel."JMC Catering Allocation";
                    jmcLine.SetRange("JMC Business Line", 'CATERING');
                    jmcLine.SetFilter("JMC Item No.", 'CA*');
                end;
            jmcBusiness::Industry:
                begin
                    jmcTarget := jmcModel."JMC Industry Allocation";
                    jmcLine.SetRange("JMC Business Line", 'ALIMENTACION');
                    jmcLine.SetFilter("JMC Item No.", 'PT*');
                end;
            else
                Error(jmcBusinessErr);
        end;
        jmcProposed := 0;
        jmcCalculated := 0;
        jmcAssigned := 0;
        jmcLine.SetRange("JMC Allocation Eligible", true);
        jmcLine.SetRange("JMC Calculation Issue", '');
        if jmcLine.FindSet() then
            repeat
                jmcAmount := Round(jmcLine."JMC Final Cost", 0.01);
                if jmcLine."JMC Cost Value Type" = jmcLine."JMC Cost Value Type"::Percentage then
                    jmcAmount := Round(jmcAmount * jmcLine."JMC Recipe BOM Cost" / 100, 0.01);
                jmcProposed += Round(jmcAmount * jmcLine."JMC Actual Production Qty.", 0.01);
                jmcCalculated += Round(Round(jmcLine."JMC Total Cost", 0.01) * jmcLine."JMC Actual Production Qty.", 0.01);
                jmcAssigned += jmcLine."JMC Assigned Industrial Cost" + jmcLine."JMC Assigned Management Cost" +
                    jmcLine."JMC Assigned Personnel Cost";
            until jmcLine.Next() = 0;
    end;

    local procedure VerifyBusinessAllocation(jmcModelCode: Code[20]; jmcBusiness: Enum "JMC Business Line Filter")
    var
        jmcTarget: Decimal;
        jmcProposed: Decimal;
        jmcCalculated: Decimal;
        jmcAssigned: Decimal;
        jmcMismatchErr: Label 'Cannot apply %1 costs. Ensure that the full allocation has been assigned and that manual cost changes balance across products.', Comment = 'ESP="No se pueden aplicar los costes de %1. Compruebe que todo el reparto esté asignado y que los cambios manuales de costes se compensen entre productos."';
    begin
        GetBusinessAllocationAmounts(jmcModelCode, jmcBusiness, jmcTarget, jmcProposed, jmcCalculated, jmcAssigned);
        if (jmcAssigned <> jmcTarget) or (jmcProposed <> jmcCalculated) then
            Error(jmcMismatchErr, jmcBusiness);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure ApplyLineIfChanged(jmcLine: Record "JMC Cost Model Line"): Boolean
    var
        jmcCost: Record "BOM Aditional Cost";
        jmcItem: Record Item;
        jmcModel: Record "JMC Cost Model";
        jmcHistory: Record "JMC C01 Cost History";
        jmcAssemblyInfo: Codeunit AlxiaAssemblyInfoManagement;
        jmcValue: Decimal;
        jmcSavedBaseRecipe: Decimal;
        jmcUnitFactor: Decimal;
        jmcAllCostsErr: Label 'C01 for item %1 applies to all costs. Disable that option in the recipe before applying an expense based only on recipe cost.', Comment = 'ESP="C01 del producto %1 se aplica a todos los costes. Desactive esa opción en la receta antes de aplicar un gasto basado solo en el coste de receta."';
        jmcRecipeChangedErr: Label 'Recipe cost for item %1 has changed. Recalculate the model before applying final totals based on its saved recipe cost.', Comment = 'ESP="El coste de receta del producto %1 ha cambiado. Recalcule el modelo antes de aplicar totales finales basados en su coste de receta guardado."';
        jmcTypeChangedErr: Label 'The C01 cost type for item %1 changed since the model was calculated. Calculate the model again before applying the final cost. The recipe has not been changed.', Comment = 'ESP="El tipo de coste C01 del producto %1 ha cambiado desde que se calculó el modelo. Calcule de nuevo el modelo antes de aplicar el coste final. No se ha cambiado la receta."';
        jmcUnitFactorErr: Label 'The saved unit conversion is missing. Calculate all costs again before applying the final cost.', Comment = 'ESP="Falta la conversión de unidad guardada. Calcule todos los costes de nuevo antes de aplicar el coste final."';
    begin
        jmcCost.LockTable();
        jmcLine.LockTable();
        jmcLine.Get(jmcLine."JMC Model Code", jmcLine."JMC Line No.");
        jmcLine.TestManualTotals();
        jmcUnitFactor := jmcLine."JMC Production Unit Factor";
        if (jmcUnitFactor <= 0) and not jmcLine."JMC Production Inputs Ready" and
           (jmcLine."JMC Net Sales Quantity" > 0) and (jmcLine."JMC Net Sales Base Qty." > 0)
        then
            jmcUnitFactor := jmcLine."JMC Net Sales Base Qty." / jmcLine."JMC Net Sales Quantity";
        if jmcUnitFactor <= 0 then
            Error(jmcUnitFactorErr);
        jmcItem.Get(jmcLine."JMC Item No.");
        jmcItem.TestField(Blocked, false);
        jmcCost.Get(jmcLine."JMC Item No.", 0, 'C01');
        if (jmcCost."Type Coste" = jmcCost."Type Coste"::"%") <> (jmcLine."JMC Recipe C01 Cost Type" = jmcLine."JMC Recipe C01 Cost Type"::Percentage) then
            Error(jmcTypeChangedErr, jmcLine."JMC Item No.");
        if jmcCost."Apply on all cost" then
            Error(jmcAllCostsErr, jmcLine."JMC Item No.");
        jmcValue := Round(jmcLine.GetFinalExpenseAmount() / jmcUnitFactor, 0.01);
        if (jmcCost."Type Coste" = jmcCost."Type Coste"::Eur) and (jmcCost.Value = jmcValue) then
            exit(false);
        jmcSavedBaseRecipe := jmcLine."JMC Recipe BOM Cost" / jmcUnitFactor;
        if Round(jmcAssemblyInfo.CalcItemCosteCalculado(jmcItem, true), 0.01) <> Round(jmcSavedBaseRecipe, 0.01) then
            Error(jmcRecipeChangedErr, jmcItem."No.");
        if jmcCost."Type Coste" <> jmcCost."Type Coste"::Eur then
            jmcCost.Validate("Type Coste", jmcCost."Type Coste"::Eur);
        jmcCost.Validate(Value, jmcValue);
        // Validate the cost, but do not require a change to the recipe status.
        jmcCost.Modify(false);
        jmcModel.Get(jmcLine."JMC Model Code");
        ClearFixedHistory(jmcItem."No.");
        jmcHistory.Init();
        jmcHistory."JMC Item No." := jmcItem."No.";
        jmcHistory."JMC Cost Value" := jmcCost.Value;
        jmcHistory."JMC Cost Type" := jmcLine."JMC Cost Value Type";
        jmcHistory."JMC Applied At" := CurrentDateTime();
        jmcHistory."JMC Applied By" := CopyStr(UserId(), 1, MaxStrLen(jmcHistory."JMC Applied By"));
        jmcHistory."JMC Model Code" := jmcLine."JMC Model Code";
        jmcHistory."JMC Starting Date" := jmcModel."JMC Starting Date";
        jmcHistory."JMC Ending Date" := jmcModel."JMC Ending Date";
        jmcHistory."JMC Base Unit" := jmcItem."Base Unit of Measure";
        jmcHistory."JMC Cost Fixed" := true;
        jmcHistory."JMC Fixed At" := jmcHistory."JMC Applied At";
        jmcHistory."JMC Fixed By" := jmcHistory."JMC Applied By";
        jmcHistory.Insert(true);
        if jmcLine."JMC Recipe C01 Cost Type" <> jmcLine."JMC Recipe C01 Cost Type"::Amount then begin
            jmcLine."JMC Recipe C01 Cost Type" := jmcLine."JMC Recipe C01 Cost Type"::Amount;
            jmcLine.Modify(false);
        end;
        exit(true);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    procedure FixHistoryEntry(var jmcSelected: Record "JMC C01 Cost History")
    var
        jmcCost: Record "BOM Aditional Cost";
        jmcHistory: Record "JMC C01 Cost History";
        jmcItem: Record Item;
        jmcTypeChangedErr: Label 'The C01 cost type for item %1 differs from the history entry. The recipe has not been changed.', Comment = 'ESP="El tipo de coste C01 del producto %1 es distinto del movimiento histórico. No se ha cambiado la receta."';
        jmcAllCostsErr: Label 'C01 for item %1 applies to all costs. Disable that option in the recipe before applying the historical value.', Comment = 'ESP="C01 del producto %1 se aplica a todos los costes. Desactive esa opción en la receta antes de aplicar el valor histórico."';
        jmcUnitChangedErr: Label 'The base unit of item %1 has changed since this historical value was applied. The recipe has not been changed.', Comment = 'ESP="La unidad base del producto %1 ha cambiado desde que se aplicó este valor histórico. No se ha cambiado la receta."';
        jmcIntermediateErr: Label 'Structure costs cannot be applied to intermediate item %1. The recipe has not been changed.', Comment = 'ESP="No se pueden aplicar costes de estructura al producto intermedio %1. No se ha modificado la receta."';
    begin
        jmcCost.LockTable();
        jmcCost.Get(jmcSelected."JMC Item No.", 0, 'C01');
        jmcHistory.LockTable();
        jmcHistory.Get(jmcSelected."JMC Entry No.");
        jmcItem.Get(jmcHistory."JMC Item No.");
        if CopyStr(jmcItem."No.", 1, 2) = 'PI' then
            Error(jmcIntermediateErr, jmcItem."No.");
        if (jmcCost."Type Coste" = jmcCost."Type Coste"::"%") <> (jmcHistory."JMC Cost Type" = jmcHistory."JMC Cost Type"::Percentage) then
            Error(jmcTypeChangedErr, jmcHistory."JMC Item No.");
        if jmcCost."Apply on all cost" then
            Error(jmcAllCostsErr, jmcHistory."JMC Item No.");
        if (jmcHistory."JMC Cost Type" = jmcHistory."JMC Cost Type"::Amount) and
           (jmcItem."Base Unit of Measure" <> jmcHistory."JMC Base Unit")
        then
            Error(jmcUnitChangedErr, jmcHistory."JMC Item No.");
        jmcCost.Validate(Value, jmcHistory."JMC Cost Value");
        jmcCost.Modify(false);
        ClearFixedHistory(jmcHistory."JMC Item No.");
        jmcSelected := jmcHistory;
        jmcSelected."JMC Cost Fixed" := true;
        jmcSelected."JMC Fixed At" := CurrentDateTime();
        jmcSelected."JMC Fixed By" := CopyStr(UserId(), 1, MaxStrLen(jmcSelected."JMC Fixed By"));
    end;

    local procedure ClearFixedHistory(jmcItemNo: Code[20])
    var
        jmcHistory: Record "JMC C01 Cost History";
    begin
        jmcHistory.LockTable();
        jmcHistory.SetRange("JMC Item No.", jmcItemNo);
        jmcHistory.SetRange("JMC Cost Fixed", true);
        jmcHistory.ModifyAll("JMC Cost Fixed", false);
    end;

    var
        JMCNotificationRecipients: Text;
        JMCNotificationGroup: Text;
        JMCNotificationItems: List of [Text];
}
