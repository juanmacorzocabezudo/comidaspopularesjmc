codeunit 53108 "JMC Cost Calculation Detail"
{
    Permissions = tabledata "JMC Cost Calculation Detail" = RIMD;

    procedure Initialize(jmcSelectedModelCode: Code[20])
    begin
        JMCBuffer.Reset();
        JMCBuffer.DeleteAll(false);
        JMCModelCode := jmcSelectedModelCode;
        JMCEntryNo := 0;
        Clear(JMCAccounting);
        Clear(JMCProduction);
        Clear(JMCResourceTotal);
        Clear(JMCDirectPersonnel);
        Clear(JMCAllocated);
        Clear(JMCPending);
        Clear(JMCResourceAllocated);
        Clear(JMCResourcePending);
    end;

    procedure InitializeSavedSources(jmcSelectedModelCode: Code[20])
    var
        jmcSaved: Record "JMC Cost Calculation Detail";
    begin
        Initialize(jmcSelectedModelCode);
        jmcSaved.SetRange("JMC Model Code", jmcSelectedModelCode);
        jmcSaved.SetFilter("JMC Detail Type", '%1|%2|%3|%4', jmcSaved."JMC Detail Type"::Accounting, jmcSaved."JMC Detail Type"::Production, jmcSaved."JMC Detail Type"::Resource, jmcSaved."JMC Detail Type"::Cronus);
        if jmcSaved.FindSet() then
            repeat
                NewDetail();
                JMCBuffer.TransferFields(jmcSaved, false);
                JMCBuffer.Insert(false);
                case jmcSaved."JMC Detail Type" of
                    jmcSaved."JMC Detail Type"::Accounting:
                        JMCAccounting[jmcSaved."JMC Classification".AsInteger()] += jmcSaved."JMC Result";
                    jmcSaved."JMC Detail Type"::Cronus:
                        JMCAccounting[jmcSaved."JMC Classification".AsInteger()] += jmcSaved."JMC Result";
                    jmcSaved."JMC Detail Type"::Production:
                        if jmcSaved."JMC Included" then
                            JMCProduction[BusinessIndex(jmcSaved."JMC Business")] += jmcSaved."JMC Result";
                    jmcSaved."JMC Detail Type"::Resource:
                        if jmcSaved."JMC Business" = '' then
                            JMCResourceTotal += jmcSaved."JMC Source Amount"
                        else
                            JMCDirectPersonnel[BusinessIndex(jmcSaved."JMC Business")] += jmcSaved."JMC Source Amount";
                end;
            until jmcSaved.Next() = 0;
    end;

    procedure SavedLineCount(jmcModelCode: Code[20]): Integer
    var
        jmcSaved: Record "JMC Cost Calculation Detail";
    begin
        jmcSaved.SetRange("JMC Model Code", jmcModelCode);
        jmcSaved.SetRange("JMC Detail Type", jmcSaved."JMC Detail Type"::Allocation);
        jmcSaved.SetRange("JMC Classification", Enum::"JMC Cost Classification".FromInteger(1));
        exit(jmcSaved.Count());
    end;

    procedure HasAssemblyProductionSources(jmcModelCode: Code[20]): Boolean
    var
        jmcSaved: Record "JMC Cost Calculation Detail";
    begin
        jmcSaved.SetRange("JMC Model Code", jmcModelCode);
        jmcSaved.SetRange("JMC Detail Type", jmcSaved."JMC Detail Type"::Production);
        jmcSaved.SetRange("JMC Source Table ID", Database::"Posted Assembly Line");
        jmcSaved.SetRange("JMC Source Entry No.", 0);
        jmcSaved.SetRange("JMC Included", true);
        exit(not jmcSaved.IsEmpty());
    end;

    procedure HasMachineProductionSources(jmcModelCode: Code[20]): Boolean
    var
        jmcSaved: Record "JMC Cost Calculation Detail";
    begin
        jmcSaved.SetRange("JMC Model Code", jmcModelCode);
        jmcSaved.SetRange("JMC Detail Type", jmcSaved."JMC Detail Type"::Production);
        jmcSaved.SetRange("JMC Source Table ID", Database::"Posted Assembly Line");
        jmcSaved.SetRange("JMC Source Entry No.", 0);
        jmcSaved.SetRange("JMC Included", true);
        jmcSaved.SetFilter("JMC Formula", '%1|%2|%3', 'MACHINE-COSTS', 'MACHINE-PERSON-ALL', 'MACHINE-PERSON-EVENT');
        exit(not jmcSaved.IsEmpty());
    end;

    procedure HasAllPersonnelSources(jmcModelCode: Code[20]): Boolean
    var
        jmcSaved: Record "JMC Cost Calculation Detail";
    begin
        jmcSaved.SetRange("JMC Model Code", jmcModelCode);
        jmcSaved.SetRange("JMC Detail Type", jmcSaved."JMC Detail Type"::Production);
        jmcSaved.SetRange("JMC Source Table ID", Database::"Posted Assembly Line");
        jmcSaved.SetRange("JMC Source Entry No.", 0);
        jmcSaved.SetRange("JMC Included", true);
        jmcSaved.SetFilter("JMC Formula", '%1|%2', 'MACHINE-PERSON-ALL', 'MACHINE-PERSON-EVENT');
        exit(not jmcSaved.IsEmpty());
    end;

    procedure HasEventMachineSources(jmcModelCode: Code[20]): Boolean
    var
        jmcSaved: Record "JMC Cost Calculation Detail";
    begin
        jmcSaved.SetRange("JMC Model Code", jmcModelCode);
        jmcSaved.SetRange("JMC Detail Type", jmcSaved."JMC Detail Type"::Production);
        jmcSaved.SetRange("JMC Source Table ID", Database::"Posted Assembly Line");
        jmcSaved.SetRange("JMC Source Entry No.", 0);
        jmcSaved.SetRange("JMC Included", true);
        jmcSaved.SetRange("JMC Formula", 'MACHINE-PERSON-EVENT');
        exit(not jmcSaved.IsEmpty());
    end;

    procedure HasInclusiveProductionSources(jmcModelCode: Code[20]): Boolean
    var
        jmcSaved: Record "JMC Cost Calculation Detail";
    begin
        jmcSaved.SetRange("JMC Model Code", jmcModelCode);
        jmcSaved.SetRange("JMC Detail Type", jmcSaved."JMC Detail Type"::Formula);
        jmcSaved.SetRange("JMC Summary Field No.", 33);
        jmcSaved.SetRange("JMC Formula", 'A + B');
        exit(not jmcSaved.IsEmpty());
    end;

    procedure HasSavedLine(jmcLine: Record "JMC Cost Model Line"): Boolean
    var
        jmcSaved: Record "JMC Cost Calculation Detail";
    begin
        jmcSaved.SetRange("JMC Model Code", jmcLine."JMC Model Code");
        jmcSaved.SetRange("JMC Detail Type", jmcSaved."JMC Detail Type"::Allocation);
        jmcSaved.SetRange("JMC Source Entry No.", jmcLine."JMC Line No.");
        jmcSaved.SetRange("JMC Item No.", jmcLine."JMC Item No.");
        jmcSaved.SetRange("JMC Unit Code", jmcLine."JMC Unit of Measure Code");
        exit(not jmcSaved.IsEmpty());
    end;

    procedure HasPersonnelStructureTotals(jmcModelCode: Code[20]): Boolean
    var
        jmcSaved: Record "JMC Cost Calculation Detail";
    begin
        jmcSaved.SetRange("JMC Model Code", jmcModelCode);
        jmcSaved.SetRange("JMC Detail Type", jmcSaved."JMC Detail Type"::Formula);
        jmcSaved.SetRange("JMC Summary Field No.", 13, 14);
        jmcSaved.SetRange("JMC Formula", 'A + B');
        if jmcSaved.Count() <> 2 then
            exit(false);
        jmcSaved.SetRange("JMC Summary Field No.", 39, 40);
        jmcSaved.SetRange("JMC Formula", 'A');
        exit(jmcSaved.Count() = 2);
    end;

    procedure HasPayrollAccountExclusion(jmcModelCode: Code[20]): Boolean
    var
        jmcSaved: Record "JMC Cost Calculation Detail";
    begin
        jmcSaved.SetRange("JMC Model Code", jmcModelCode);
        jmcSaved.SetRange("JMC Detail Type", jmcSaved."JMC Detail Type"::Formula);
        jmcSaved.SetRange("JMC Summary Field No.", 0);
        jmcSaved.SetRange("JMC Formula", 'PAYROLL-ACCOUNT-EXCLUSION');
        exit(not jmcSaved.IsEmpty());
    end;

    procedure HasCentPrecision(jmcModelCode: Code[20]): Boolean
    var
        jmcSaved: Record "JMC Cost Calculation Detail";
    begin
        jmcSaved.SetRange("JMC Model Code", jmcModelCode);
        jmcSaved.SetRange("JMC Detail Type", jmcSaved."JMC Detail Type"::Formula);
        jmcSaved.SetRange("JMC Summary Field No.", 0);
        jmcSaved.SetRange("JMC Formula", 'CENT-UNIT-COSTS');
        exit(not jmcSaved.IsEmpty());
    end;

    procedure AddAccounting(jmcEntry: Record "G/L Entry"; jmcAccount: Record "G/L Account")
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::Accounting;
        JMCBuffer."JMC Source Entry No." := jmcEntry."Entry No.";
        JMCBuffer."JMC Posting Date" := jmcEntry."Posting Date";
        JMCBuffer."JMC Effective Date" := jmcEntry."Posting Date";
        JMCBuffer."JMC Document No." := jmcEntry."Document No.";
        JMCBuffer."JMC Account No." := jmcAccount."No.";
        JMCBuffer."JMC Classification" := jmcAccount."JMC Cost Classification";
        JMCBuffer."JMC Description" := CopyStr(jmcAccount.Name + ': ' + jmcEntry.Description, 1, MaxStrLen(JMCBuffer."JMC Description"));
        JMCBuffer."JMC Source Amount" := jmcEntry.Amount;
        JMCBuffer."JMC Raw Result" := jmcEntry.Amount;
        JMCBuffer."JMC Result" := Round(jmcEntry.Amount, 0.01);
        JMCBuffer."JMC Included" := true;
        JMCBuffer.Insert(false);
        JMCAccounting[jmcAccount."JMC Cost Classification".AsInteger()] += Round(jmcEntry.Amount, 0.01);
    end;

    procedure AddCronus(jmcEntry: Record "JMC Cronus"; jmcAccount: Record "G/L Account")
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::Cronus;
        JMCBuffer."JMC Source Table ID" := Database::"JMC Cronus";
        JMCBuffer."JMC Source Entry No." := jmcEntry."JMC Entry No.";
        JMCBuffer."JMC Posting Date" := jmcEntry."JMC Posting Date";
        JMCBuffer."JMC Effective Date" := jmcEntry."JMC Posting Date";
        JMCBuffer."JMC Account No." := jmcAccount."No.";
        JMCBuffer."JMC Classification" := jmcAccount."JMC Cost Classification";
        JMCBuffer."JMC Description" := CopyStr(jmcEntry."JMC Concept", 1, MaxStrLen(JMCBuffer."JMC Description"));
        JMCBuffer."JMC Business" := jmcEntry."JMC Business Line";
        JMCBuffer."JMC Resource No." := jmcEntry."JMC Resource No.";
        JMCBuffer."JMC Source Amount" := jmcEntry."JMC Amount";
        JMCBuffer."JMC Raw Result" := -jmcEntry."JMC Amount";
        JMCBuffer."JMC Result" := Round(-jmcEntry."JMC Amount", 0.01);
        JMCBuffer."JMC Included" := true;
        JMCBuffer.Insert(false);
        JMCAccounting[jmcAccount."JMC Cost Classification".AsInteger()] -= Round(jmcEntry."JMC Amount", 0.01);
    end;

    procedure AddProduction(jmcEntry: Record "Item Ledger Entry"; jmcBusiness: Code[20]; jmcIncluded: Boolean; jmcIssue: Text; jmcEffectiveDate: Date; jmcSourceItemNo: Code[20])
    var
        jmcConsumptionLbl: Label 'Assembly consumption: %1', Comment = 'ESP="Consumo de ensamblado: %1"';
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::Production;
        JMCBuffer."JMC Source Entry No." := jmcEntry."Entry No.";
        JMCBuffer."JMC Posting Date" := jmcEntry."Posting Date";
        JMCBuffer."JMC Effective Date" := jmcEffectiveDate;
        JMCBuffer."JMC Document No." := jmcEntry."Document No.";
        JMCBuffer."JMC Item No." := jmcEntry."Item No.";
        JMCBuffer."JMC Source Item No." := jmcSourceItemNo;
        JMCBuffer."JMC Unit Code" := jmcEntry."Unit of Measure Code";
        JMCBuffer."JMC Description" := jmcEntry.Description;
        if jmcEntry."Entry Type" = jmcEntry."Entry Type"::"Assembly Consumption" then
            JMCBuffer."JMC Description" := CopyStr(StrSubstNo(jmcConsumptionLbl, jmcEntry.Description), 1, MaxStrLen(JMCBuffer."JMC Description"));
        JMCBuffer."JMC Business" := jmcBusiness;
        JMCBuffer."JMC Source Amount" := jmcEntry."Cost Amount (Actual)";
        JMCBuffer."JMC Quantity" := jmcEntry.Quantity;
        JMCBuffer."JMC Included" := jmcIncluded;
        JMCBuffer."JMC Issue" := CopyStr(jmcIssue, 1, MaxStrLen(JMCBuffer."JMC Issue"));
        if jmcIncluded then begin
            JMCBuffer."JMC Raw Result" := jmcEntry."Cost Amount (Actual)";
            JMCBuffer."JMC Result" := jmcEntry."Cost Amount (Actual)";
            JMCProduction[BusinessIndex(jmcBusiness)] += jmcEntry."Cost Amount (Actual)";
        end;
        JMCBuffer.Insert(false);
    end;

    procedure AddProductionZeroAdjustment(jmcItemNo: Code[20]; jmcBusiness: Code[20]; jmcNetCost: Decimal)
    var
        jmcAdjustmentLbl: Label 'Adjustment of negative net production cost to zero', Comment = 'ESP="Ajuste a cero del coste de producción negativo"';
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::Production;
        JMCBuffer."JMC Item No." := jmcItemNo;
        JMCBuffer."JMC Source Item No." := jmcItemNo;
        JMCBuffer."JMC Description" := jmcAdjustmentLbl;
        JMCBuffer."JMC Business" := jmcBusiness;
        JMCBuffer."JMC Included" := true;
        JMCBuffer."JMC Raw Result" := -jmcNetCost;
        JMCBuffer."JMC Result" := -jmcNetCost;
        JMCBuffer.Insert(false);
        JMCProduction[BusinessIndex(jmcBusiness)] -= jmcNetCost;
    end;

    procedure AddAssemblySelection(jmcHeader: Record "Posted Assembly Header"; jmcBusiness: Code[20]; jmcEffectiveDate: Date)
    var
        jmcSelectedLbl: Label 'Selected posted assembly', Comment = 'ESP="Ensamblado registrado seleccionado"';
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::Production;
        JMCBuffer."JMC Source Table ID" := Database::"Posted Assembly Line";
        JMCBuffer."JMC Posting Date" := jmcHeader."Posting Date";
        JMCBuffer."JMC Effective Date" := jmcEffectiveDate;
        JMCBuffer."JMC Document No." := jmcHeader."No.";
        JMCBuffer."JMC Item No." := jmcHeader."Item No.";
        JMCBuffer."JMC Source Item No." := jmcHeader."Item No.";
        JMCBuffer."JMC Description" := jmcSelectedLbl;
        JMCBuffer."JMC Business" := jmcBusiness;
        JMCBuffer."JMC Quantity" := jmcHeader."Quantity (Base)";
        JMCBuffer."JMC Formula" := 'MACHINE-PERSON-EVENT';
        JMCBuffer."JMC Included" := true;
        JMCBuffer.Insert(false);
    end;

    procedure AddProductionLine(jmcHeader: Record "Posted Assembly Header"; jmcLine: Record "Posted Assembly Line"; jmcBusiness: Code[20]; jmcEffectiveDate: Date)
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::Production;
        JMCBuffer."JMC Source Table ID" := Database::"Posted Assembly Line";
        JMCBuffer."JMC Source Entry No." := jmcLine."Line No.";
        JMCBuffer."JMC Posting Date" := jmcHeader."Posting Date";
        JMCBuffer."JMC Effective Date" := jmcEffectiveDate;
        JMCBuffer."JMC Document No." := jmcHeader."No.";
        if jmcLine.Type = jmcLine.Type::Resource then
            JMCBuffer."JMC Resource No." := jmcLine."No."
        else
            JMCBuffer."JMC Item No." := jmcLine."No.";
        JMCBuffer."JMC Source Item No." := jmcHeader."Item No.";
        JMCBuffer."JMC Unit Code" := jmcLine."Unit of Measure Code";
        JMCBuffer."JMC Description" := jmcLine.Description;
        JMCBuffer."JMC Business" := jmcBusiness;
        JMCBuffer."JMC Quantity" := jmcLine.Quantity;
        JMCBuffer."JMC Source Amount" := jmcLine."Cost Amount";
        JMCBuffer."JMC Raw Result" := jmcLine."Cost Amount";
        JMCBuffer."JMC Result" := Round(jmcLine."Cost Amount", 0.01);
        JMCBuffer."JMC Included" := true;
        JMCBuffer.Insert(false);
        JMCProduction[BusinessIndex(jmcBusiness)] += Round(jmcLine."Cost Amount", 0.01);
    end;

    procedure AddEventMachine(jmcEvent: Record Evento; jmcAssignment: Record "Asignacion Recursos Eventos"; jmcAmount: Decimal)
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::Production;
        JMCBuffer."JMC Source Table ID" := Database::"Asignacion Recursos Eventos";
        JMCBuffer."JMC Source Entry No." := jmcAssignment."Linea Recurso Evento";
        JMCBuffer."JMC Posting Date" := jmcEvent."Fecha Evento";
        JMCBuffer."JMC Effective Date" := jmcEvent."Fecha Evento";
        JMCBuffer."JMC Document No." := jmcEvent."Codigo Evento";
        JMCBuffer."JMC Resource No." := jmcAssignment."Codigo Recurso";
        JMCBuffer."JMC Description" := CopyStr(jmcAssignment.Descripcion, 1, MaxStrLen(JMCBuffer."JMC Description"));
        JMCBuffer."JMC Business" := 'CATERING';
        JMCBuffer."JMC Quantity" := jmcAssignment.Cantidad;
        JMCBuffer."JMC Source Amount" := jmcAmount;
        JMCBuffer."JMC Raw Result" := jmcAmount;
        JMCBuffer."JMC Result" := jmcAmount;
        JMCBuffer."JMC Included" := true;
        JMCBuffer.Insert(false);
        JMCProduction[1] += jmcAmount;
    end;

    procedure AddAssemblyProduction(jmcHeader: Record "Posted Assembly Header"; jmcBusiness: Code[20]; jmcEffectiveDate: Date)
    var
        jmcHeaderLbl: Label 'Posted assembly cost', Comment = 'ESP="Coste del ensamblado registrado"';
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::Production;
        JMCBuffer."JMC Source Table ID" := Database::"Posted Assembly Header";
        JMCBuffer."JMC Posting Date" := jmcHeader."Posting Date";
        JMCBuffer."JMC Effective Date" := jmcEffectiveDate;
        JMCBuffer."JMC Document No." := jmcHeader."No.";
        JMCBuffer."JMC Item No." := jmcHeader."Item No.";
        JMCBuffer."JMC Source Item No." := jmcHeader."Item No.";
        JMCBuffer."JMC Description" := jmcHeaderLbl;
        JMCBuffer."JMC Business" := jmcBusiness;
        JMCBuffer."JMC Quantity" := jmcHeader."Quantity (Base)";
        JMCBuffer."JMC Source Amount" := jmcHeader."Cost Amount";
        JMCBuffer."JMC Raw Result" := jmcHeader."Cost Amount";
        JMCBuffer."JMC Result" := jmcHeader."Cost Amount";
        JMCBuffer."JMC Included" := true;
        JMCBuffer.Insert(false);
        JMCProduction[BusinessIndex(jmcBusiness)] += jmcHeader."Cost Amount";
    end;

    procedure AddIntermediateDeduction(jmcConsumption: Record "Item Ledger Entry"; jmcApplication: Record "Item Application Entry"; jmcProducer: Record "Posted Assembly Header"; jmcBusiness: Code[20]; jmcEffectiveDate: Date; jmcQuantity: Decimal; jmcAmount: Decimal)
    var
        jmcDeductionLbl: Label 'Deduction for manufactured intermediate', Comment = 'ESP="Descuento por producto intermedio fabricado"';
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::Production;
        JMCBuffer."JMC Source Entry No." := jmcConsumption."Entry No.";
        JMCBuffer."JMC Posting Date" := jmcConsumption."Posting Date";
        JMCBuffer."JMC Effective Date" := jmcEffectiveDate;
        JMCBuffer."JMC Document No." := jmcConsumption."Document No.";
        JMCBuffer."JMC Item No." := jmcConsumption."Item No.";
        JMCBuffer."JMC Source Item No." := jmcConsumption."Source No.";
        JMCBuffer."JMC Description" := jmcDeductionLbl;
        JMCBuffer."JMC Business" := jmcBusiness;
        JMCBuffer."JMC Quantity" := jmcQuantity;
        JMCBuffer."JMC Producer Document No." := jmcProducer."No.";
        JMCBuffer."JMC Producer Base Quantity" := jmcProducer."Quantity (Base)";
        JMCBuffer."JMC Application Entry No." := jmcApplication."Entry No.";
        JMCBuffer."JMC Source Amount" := jmcProducer."Cost Amount";
        JMCBuffer."JMC Raw Result" := -jmcAmount;
        JMCBuffer."JMC Result" := -jmcAmount;
        JMCBuffer."JMC Included" := true;
        JMCBuffer.Insert(false);
        JMCProduction[BusinessIndex(jmcBusiness)] -= jmcAmount;
    end;

    procedure AddResource(jmcEntry: Record "Res. Ledger Entry"; jmcResource: Record Resource)
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::Resource;
        JMCBuffer."JMC Source Entry No." := jmcEntry."Entry No.";
        JMCBuffer."JMC Posting Date" := jmcEntry."Posting Date";
        JMCBuffer."JMC Document No." := jmcEntry."Document No.";
        JMCBuffer."JMC Resource No." := jmcEntry."Resource No.";
        JMCBuffer."JMC Description" := CopyStr(jmcResource.Name + ': ' + jmcEntry.Description, 1, MaxStrLen(JMCBuffer."JMC Description"));
        JMCBuffer."JMC Source Amount" := jmcEntry."Total Cost";
        JMCBuffer."JMC Quantity" := jmcEntry.Quantity;
        JMCBuffer."JMC Included" := true;
        JMCBuffer."JMC Raw Result" := jmcEntry."Total Cost";
        JMCBuffer."JMC Result" := jmcEntry."Total Cost";
        JMCBuffer.Insert(false);
        JMCResourceTotal += jmcEntry."Total Cost";
    end;

    procedure AddResourceBusinessFund(jmcBusiness: Integer; jmcResourceCost: Decimal; jmcPercentage: Decimal; jmcFormula: Text; jmcRaw: Decimal; jmcResult: Decimal)
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::"Resource Fund";
        JMCBuffer."JMC Business" := BusinessCode(jmcBusiness);
        JMCBuffer."JMC Included" := true;
        SetCalculation(jmcResourceCost, jmcPercentage, 0, jmcFormula, jmcRaw, jmcResult);
        JMCBuffer.Insert(false);
    end;

    procedure AddPersonnelSource(jmcTableID: Integer; jmcEntryNo: Integer; jmcDate: Date; jmcDocumentNo: Code[20]; jmcResourceNo: Code[20]; jmcDescription: Text; jmcBusiness: Code[20]; jmcAmount: Decimal; jmcQuantity: Decimal; jmcEffectiveDate: Date)
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::Resource;
        JMCBuffer."JMC Source Table ID" := jmcTableID;
        JMCBuffer."JMC Source Entry No." := jmcEntryNo;
        JMCBuffer."JMC Posting Date" := jmcDate;
        JMCBuffer."JMC Effective Date" := jmcEffectiveDate;
        JMCBuffer."JMC Document No." := jmcDocumentNo;
        JMCBuffer."JMC Resource No." := jmcResourceNo;
        JMCBuffer."JMC Description" := CopyStr(jmcDescription, 1, MaxStrLen(JMCBuffer."JMC Description"));
        JMCBuffer."JMC Business" := jmcBusiness;
        JMCBuffer."JMC Source Amount" := jmcAmount;
        JMCBuffer."JMC Quantity" := jmcQuantity;
        JMCBuffer."JMC Included" := true;
        SetCalculation(jmcAmount, 0, 0, 'A', jmcAmount, jmcAmount);
        JMCBuffer.Insert(false);
        if jmcBusiness = '' then
            JMCResourceTotal += jmcAmount
        else
            JMCDirectPersonnel[BusinessIndex(jmcBusiness)] += jmcAmount;
    end;

    procedure AddPayrollPostingDetail(jmcPostingDetail: Record "JMC Payroll Posting Detail")
    begin
        AddPersonnelSource(Database::"JMC Payroll Posting Detail", jmcPostingDetail."JMC Entry Line No.", jmcPostingDetail."JMC Posting Date",
            jmcPostingDetail."JMC Document No.", jmcPostingDetail."JMC Resource No.", jmcPostingDetail."JMC Description", '',
            Round(jmcPostingDetail."JMC Amount", 0.01), 0, jmcPostingDetail."JMC Posting Date");
        JMCBuffer."JMC Source Record ID" := jmcPostingDetail.RecordId();
        JMCBuffer."JMC Account No." := jmcPostingDetail."JMC G/L Account No.";
        JMCBuffer.Modify(false);
    end;

    procedure AddPersonnelBusinessFund(jmcBusiness: Integer; jmcFixed: Decimal; jmcCateringPct: Decimal; jmcResult: Decimal)
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::"Resource Fund";
        JMCBuffer."JMC Business" := BusinessCode(jmcBusiness);
        JMCBuffer."JMC Included" := true;
        if jmcBusiness = 1 then
            SetCalculation(jmcFixed, jmcCateringPct, 0, 'ROUND(A * B / 100)', jmcFixed * jmcCateringPct / 100, jmcResult)
        else
            SetCalculation(jmcFixed, jmcCateringPct, 0, 'A - ROUND(A * B / 100)', jmcFixed - Round(jmcFixed * jmcCateringPct / 100, 0.01), jmcResult);
        JMCBuffer.Insert(false);
    end;

    procedure AddResourceAllocation(jmcLine: Record "JMC Cost Model Line"; jmcBusiness: Integer; jmcWeight: Decimal; jmcBase: Decimal; jmcFund: Decimal; jmcResult: Decimal)
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::"Resource Allocation";
        JMCBuffer."JMC Source Entry No." := jmcLine."JMC Line No.";
        JMCBuffer."JMC Item No." := jmcLine."JMC Item No.";
        JMCBuffer."JMC Description" := jmcLine."JMC Item Description";
        JMCBuffer."JMC Unit Code" := jmcLine."JMC Unit of Measure Code";
        JMCBuffer."JMC Business" := BusinessCode(jmcBusiness);
        JMCBuffer."JMC Method" := jmcLine."JMC Allocation Method";
        JMCBuffer."JMC Quantity" := jmcLine."JMC Actual Production Qty.";
        JMCBuffer."JMC Base Quantity" := jmcWeight;
        JMCBuffer."JMC Included" := jmcLine."JMC Allocation Eligible";
        SetCalculation(jmcWeight, jmcBase, jmcFund, 'C * A / B', jmcFund * jmcWeight / jmcBase, jmcResult);
        JMCBuffer.Insert(false);
        JMCResourceAllocated[jmcBusiness] += jmcResult;
    end;

    procedure AddResourcePending(jmcBusiness: Integer; jmcAmount: Decimal)
    var
        jmcNoBaseLbl: Label 'The business has no positive eligible production quantity for personnel cost.', Comment = 'ESP="El negocio no tiene una cantidad de fabricación positiva apta para repartir el coste de personal."';
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::"Resource Pending";
        JMCBuffer."JMC Business" := BusinessCode(jmcBusiness);
        JMCBuffer."JMC Method" := Enum::"JMC Cost Allocation Method"::Sales;
        JMCBuffer."JMC Included" := true;
        JMCBuffer."JMC Issue" := jmcNoBaseLbl;
        SetCalculation(jmcAmount, 0, 0, 'A', jmcAmount, jmcAmount);
        JMCBuffer.Insert(false);
        JMCResourcePending[jmcBusiness] += jmcAmount;
    end;

    procedure AddAllocation(jmcLine: Record "JMC Cost Model Line"; jmcBusiness: Integer; jmcWeight: Decimal; jmcBase: Decimal; jmcIndustrialFund: Decimal; jmcManagementFund: Decimal; jmcBaseRecipeCost: Decimal)
    var
        jmcCategory: Integer;
        jmcFunds: array[2] of Decimal;
        jmcAmounts: array[2] of Decimal;
    begin
        jmcFunds[1] := jmcIndustrialFund;
        jmcFunds[2] := jmcManagementFund;
        jmcAmounts[1] := jmcLine."JMC Assigned Industrial Cost";
        jmcAmounts[2] := jmcLine."JMC Assigned Management Cost";
        for jmcCategory := 1 to 2 do begin
            NewDetail();
            JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::Allocation;
            JMCBuffer."JMC Source Entry No." := jmcLine."JMC Line No.";
            JMCBuffer."JMC Item No." := jmcLine."JMC Item No.";
            JMCBuffer."JMC Description" := jmcLine."JMC Item Description";
            JMCBuffer."JMC Unit Code" := jmcLine."JMC Unit of Measure Code";
            JMCBuffer."JMC Quantity" := jmcLine."JMC Actual Production Qty.";
            JMCBuffer."JMC Base Quantity" := jmcWeight;
            JMCBuffer."JMC Base Recipe Cost" := jmcBaseRecipeCost;
            JMCBuffer."JMC Method" := jmcLine."JMC Allocation Method";
            JMCBuffer."JMC Classification" := Enum::"JMC Cost Classification".FromInteger(jmcCategory);
            JMCBuffer."JMC Included" := jmcLine."JMC Allocation Eligible";
            JMCBuffer."JMC Issue" := jmcLine."JMC Calculation Issue";
            JMCBuffer."JMC Business" := BusinessCode(jmcBusiness);
            SetCalculation(jmcWeight, jmcBase, jmcFunds[jmcCategory], 'C * A / B', 0, jmcAmounts[jmcCategory]);
            if jmcBase > 0 then begin
                JMCBuffer."JMC Raw Result" := jmcFunds[jmcCategory] * jmcWeight / jmcBase;
                JMCBuffer."JMC Rounding Difference" := jmcAmounts[jmcCategory] - JMCBuffer."JMC Raw Result";
            end;
            JMCBuffer.Insert(false);
            if jmcLine."JMC Allocation Eligible" then
                JMCAllocated[jmcBusiness, jmcCategory] += jmcAmounts[jmcCategory];
        end;
    end;

    procedure AddPending(jmcBusiness: Integer; jmcIndustrial: Decimal; jmcManagement: Decimal)
    var
        jmcCategory: Integer;
        jmcAmounts: array[2] of Decimal;
        jmcNoBaseLbl: Label 'The business has no positive eligible allocation base.', Comment = 'ESP="El negocio no tiene base positiva apta para repartir."';
    begin
        jmcAmounts[1] := jmcIndustrial;
        jmcAmounts[2] := jmcManagement;
        for jmcCategory := 1 to 2 do begin
            NewDetail();
            JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::Pending;
            JMCBuffer."JMC Business" := BusinessCode(jmcBusiness);
            JMCBuffer."JMC Method" := Enum::"JMC Cost Allocation Method"::Sales;
            JMCBuffer."JMC Classification" := Enum::"JMC Cost Classification".FromInteger(jmcCategory);
            JMCBuffer."JMC Issue" := jmcNoBaseLbl;
            JMCBuffer."JMC Included" := true;
            SetCalculation(jmcAmounts[jmcCategory], 0, 0, 'A', jmcAmounts[jmcCategory], jmcAmounts[jmcCategory]);
            JMCBuffer.Insert(false);
            JMCPending[jmcBusiness, jmcCategory] := jmcAmounts[jmcCategory];
        end;
    end;

    procedure AddUnitGroup(jmcBusiness: Integer; jmcUnitCode: Code[10]; jmcRecipeValue: Decimal; jmcBusinessBase: Decimal; jmcIndustrialFund: Decimal; jmcManagementFund: Decimal; jmcIndustrial: Decimal; jmcManagement: Decimal)
    var
        jmcCategory: Integer;
        jmcFunds: array[2] of Decimal;
        jmcAmounts: array[2] of Decimal;
    begin
        jmcFunds[1] := jmcIndustrialFund;
        jmcFunds[2] := jmcManagementFund;
        jmcAmounts[1] := jmcIndustrial;
        jmcAmounts[2] := jmcManagement;
        for jmcCategory := 1 to 2 do begin
            NewDetail();
            JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::"Unit Group";
            JMCBuffer."JMC Business" := BusinessCode(jmcBusiness);
            JMCBuffer."JMC Unit Code" := jmcUnitCode;
            JMCBuffer."JMC Method" := Enum::"JMC Cost Allocation Method"::Sales;
            JMCBuffer."JMC Classification" := Enum::"JMC Cost Classification".FromInteger(jmcCategory);
            JMCBuffer."JMC Included" := true;
            SetCalculation(jmcRecipeValue, jmcBusinessBase, jmcFunds[jmcCategory], 'C * A / B', jmcFunds[jmcCategory] * jmcRecipeValue / jmcBusinessBase, jmcAmounts[jmcCategory]);
            JMCBuffer.Insert(false);
        end;
    end;

    procedure AddBusinessFund(jmcBusiness: Integer; jmcCategory: Integer; jmcA: Decimal; jmcB: Decimal; jmcFormula: Text; jmcRaw: Decimal; jmcResult: Decimal)
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::"Business Fund";
        JMCBuffer."JMC Business" := BusinessCode(jmcBusiness);
        JMCBuffer."JMC Classification" := Enum::"JMC Cost Classification".FromInteger(jmcCategory);
        JMCBuffer."JMC Included" := true;
        SetCalculation(jmcA, jmcB, 0, jmcFormula, jmcRaw, jmcResult);
        JMCBuffer.Insert(false);
    end;

    procedure Save(jmcModel: Record "JMC Cost Model")
    var
        jmcDetail: Record "JMC Cost Calculation Detail";
        jmcCategory: Integer;
        jmcMismatchErr: Label 'The saved breakdown does not reconcile with the calculated model. The calculation has not been saved.', Comment = 'ESP="El desglose no concilia con el modelo calculado. El cálculo no se ha guardado."';
    begin
        jmcModel.TestField("JMC Code");
        if JMCModelCode <> jmcModel."JMC Code" then
            Error(jmcMismatchErr);
        if Differs(Round(JMCAccounting[1], 0.01) + jmcModel."JMC Unapplied Payroll Cost", jmcModel."JMC Fixed Industrial Fund") or
           Differs(Round(JMCAccounting[2], 0.01), jmcModel."JMC Fixed Management Fund") or
           Differs(JMCProduction[1] + Round(JMCDirectPersonnel[1], 0.01), jmcModel."JMC Catering Production Cost") or
           Differs(JMCProduction[2] + Round(JMCDirectPersonnel[2], 0.01), jmcModel."JMC Industry Production Cost") or
           Differs(Round(JMCResourceTotal, 0.01), jmcModel."JMC Fixed Resource Cost") or
           Differs(Round(JMCDirectPersonnel[1], 0.01), jmcModel."JMC Catering Direct Personnel") or
           Differs(Round(JMCDirectPersonnel[2], 0.01), jmcModel."JMC Industry Direct Personnel")
        then
            Error(jmcMismatchErr);
        if Differs(jmcModel."JMC Fixed Industrial Fund" + jmcModel."JMC Fixed Management Fund" +
                   jmcModel."JMC Fixed Resource Cost", jmcModel."JMC Total Structure Cost") or
           Differs(jmcModel."JMC Catering Allocation" + jmcModel."JMC Industry Allocation", jmcModel."JMC Total Structure Cost") or
           Differs(JMCAllocated[1, 1] + JMCAllocated[1, 2] + JMCPending[1, 1] + JMCPending[1, 2] +
                   JMCResourceAllocated[1] + JMCResourcePending[1], jmcModel."JMC Catering Allocation") or
           Differs(JMCAllocated[2, 1] + JMCAllocated[2, 2] + JMCPending[2, 1] + JMCPending[2, 2] +
                   JMCResourceAllocated[2] + JMCResourcePending[2], jmcModel."JMC Industry Allocation")
        then
            Error(jmcMismatchErr);
        for jmcCategory := 1 to 2 do begin
            if Differs(JMCAllocated[1, jmcCategory] + JMCAllocated[2, jmcCategory] +
                       JMCPending[1, jmcCategory] + JMCPending[2, jmcCategory],
                       Round(JMCAccounting[jmcCategory], 0.01) + PayrollAllocationForCategory(jmcModel, jmcCategory))
            then
                Error(jmcMismatchErr);
            if jmcCategory = 1 then begin
                if Differs(JMCResourceAllocated[jmcCategory] + JMCResourcePending[jmcCategory], jmcModel."JMC Catering Resource Allocation") then
                    Error(jmcMismatchErr);
            end else
                if Differs(JMCResourceAllocated[jmcCategory] + JMCResourcePending[jmcCategory], jmcModel."JMC Industry Resource Allocation") then
                    Error(jmcMismatchErr);
        end;
        AddSummaries(jmcModel);
        jmcDetail.LockTable();
        DeleteSaved(jmcModel."JMC Code");
        JMCBuffer.Reset();
        if JMCBuffer.FindSet() then
            repeat
                jmcDetail := JMCBuffer;
                jmcDetail."JMC Calculated At" := jmcModel."JMC Calculated At";
                jmcDetail."JMC Starting Date" := jmcModel."JMC Starting Date";
                jmcDetail."JMC Ending Date" := jmcModel."JMC Ending Date";
                jmcDetail."JMC Account Filter" := jmcModel."JMC Account Filter";
                jmcDetail.Insert(false);
            until JMCBuffer.Next() = 0;
        jmcDetail.Reset();
        jmcDetail.SetRange("JMC Model Code", jmcModel."JMC Code");
        jmcDetail.SetRange("JMC Detail Type", jmcDetail."JMC Detail Type"::Formula);
        if jmcDetail.Count() <> 21 then
            Error(jmcMismatchErr);
        DeleteSaved('');
    end;

    procedure DeleteSaved(jmcModelCode: Code[20])
    var
        jmcDetail: Record "JMC Cost Calculation Detail";
    begin
        jmcDetail.SetRange("JMC Model Code", jmcModelCode);
        jmcDetail.DeleteAll(false);
    end;

    local procedure AddSummaries(jmcModel: Record "JMC Cost Model")
    begin
        AddSummary(0, 0, 0, 'PAYROLL-ACCOUNT-EXCLUSION', 0, 0);
        AddSummary(0, 0, 0, 'CENT-UNIT-COSTS', 0, 0);
        AddSummary(jmcModel.FieldNo("JMC Total Structure Cost"), jmcModel."JMC Fixed Industrial Fund" + jmcModel."JMC Fixed Management Fund", jmcModel."JMC Fixed Resource Cost", 'A + B', jmcModel."JMC Fixed Industrial Fund" + jmcModel."JMC Fixed Management Fund" + jmcModel."JMC Fixed Resource Cost", jmcModel."JMC Total Structure Cost");
        AddSummary(jmcModel.FieldNo("JMC Fixed Industrial Fund"), Round(JMCAccounting[1], 0.01), jmcModel."JMC Unapplied Payroll Cost", 'A + B', Round(JMCAccounting[1], 0.01) + jmcModel."JMC Unapplied Payroll Cost", jmcModel."JMC Fixed Industrial Fund");
        AddSummary(jmcModel.FieldNo("JMC Fixed Management Fund"), JMCAccounting[2], 0, 'A', JMCAccounting[2], jmcModel."JMC Fixed Management Fund");
        AddSummary(jmcModel.FieldNo("JMC Catering Production Cost"), JMCProduction[1], jmcModel."JMC Catering Direct Personnel", 'A + B', JMCProduction[1] + jmcModel."JMC Catering Direct Personnel", jmcModel."JMC Catering Production Cost");
        AddSummary(jmcModel.FieldNo("JMC Industry Production Cost"), JMCProduction[2], jmcModel."JMC Industry Direct Personnel", 'A + B', JMCProduction[2] + jmcModel."JMC Industry Direct Personnel", jmcModel."JMC Industry Production Cost");
        AddSummary(jmcModel.FieldNo("JMC Catering Structure Pct."), JMCProduction[1] + jmcModel."JMC Catering Direct Personnel", JMCProduction[2] + jmcModel."JMC Industry Direct Personnel", 'A / (A + B) * 100', jmcModel."JMC Catering Structure Pct.", jmcModel."JMC Catering Structure Pct.");
        AddSummary(jmcModel.FieldNo("JMC Industry Structure Pct."), jmcModel."JMC Catering Structure Pct.", 0, '100 - A', 100 - jmcModel."JMC Catering Structure Pct.", jmcModel."JMC Industry Structure Pct.");
        AddSummary(jmcModel.FieldNo("JMC Catering Allocation"), jmcModel."JMC Catering Allocation" - jmcModel."JMC Catering Resource Allocation", jmcModel."JMC Catering Resource Allocation", 'A + B', jmcModel."JMC Catering Allocation", jmcModel."JMC Catering Allocation");
        AddSummary(jmcModel.FieldNo("JMC Industry Allocation"), jmcModel."JMC Industry Allocation" - jmcModel."JMC Industry Resource Allocation", jmcModel."JMC Industry Resource Allocation", 'A + B', jmcModel."JMC Industry Allocation", jmcModel."JMC Industry Allocation");
        AddSummary(jmcModel.FieldNo("JMC Production Dimension"), JMCProduction[1], JMCProduction[2], 'PREFIX: CA | PT', 0, 0);
        AddSummary(jmcModel.FieldNo("JMC Sales Pending Industrial"), JMCPending[1, 1], JMCPending[2, 1], 'A + B', JMCPending[1, 1] + JMCPending[2, 1], jmcModel."JMC Sales Pending Industrial");
        AddSummary(jmcModel.FieldNo("JMC Sales Pending Management"), JMCPending[1, 2], JMCPending[2, 2], 'A + B', JMCPending[1, 2] + JMCPending[2, 2], jmcModel."JMC Sales Pending Management");
        AddSummary(jmcModel.FieldNo("JMC Fixed Resource Cost"), JMCResourceTotal, 0, 'A', JMCResourceTotal, jmcModel."JMC Fixed Resource Cost");
        AddSummary(jmcModel.FieldNo("JMC Industry Resource Allocation"), jmcModel."JMC Industry Resource Allocation", 0, 'A', jmcModel."JMC Industry Resource Allocation", jmcModel."JMC Industry Resource Allocation");
        AddSummary(jmcModel.FieldNo("JMC Catering Resource Allocation"), jmcModel."JMC Catering Resource Allocation", 0, 'A', jmcModel."JMC Catering Resource Allocation", jmcModel."JMC Catering Resource Allocation");
        AddSummary(jmcModel.FieldNo("JMC Catering Direct Personnel"), JMCDirectPersonnel[1], 0, 'A', JMCDirectPersonnel[1], jmcModel."JMC Catering Direct Personnel");
        AddSummary(jmcModel.FieldNo("JMC Industry Direct Personnel"), JMCDirectPersonnel[2], 0, 'A', JMCDirectPersonnel[2], jmcModel."JMC Industry Direct Personnel");
        AddSummary(jmcModel.FieldNo("JMC Resource Cost Pending"), JMCResourcePending[1], JMCResourcePending[2], 'A + B', JMCResourcePending[1] + JMCResourcePending[2], jmcModel."JMC Resource Cost Pending");
        AddSummary(jmcModel.FieldNo("JMC Unapplied Payroll Cost"), jmcModel."JMC Variable Payroll Cost", jmcModel."JMC Catering Direct Personnel" + jmcModel."JMC Industry Direct Personnel", 'MAX(A - B, 0)', jmcModel."JMC Unapplied Payroll Cost", jmcModel."JMC Unapplied Payroll Cost");
    end;

    local procedure PayrollAllocationForCategory(jmcModel: Record "JMC Cost Model"; jmcCategory: Integer): Decimal
    begin
        if jmcCategory = 1 then
            exit(jmcModel."JMC Unapplied Payroll Cost");
        exit(0);
    end;

    local procedure AddSummary(jmcFieldNo: Integer; jmcA: Decimal; jmcB: Decimal; jmcFormula: Text; jmcRaw: Decimal; jmcResult: Decimal)
    begin
        NewDetail();
        JMCBuffer."JMC Detail Type" := JMCBuffer."JMC Detail Type"::Formula;
        JMCBuffer."JMC Summary Field No." := jmcFieldNo;
        SetCalculation(jmcA, jmcB, 0, jmcFormula, jmcRaw, jmcResult);
        JMCBuffer.Insert(false);
    end;

    local procedure NewDetail()
    begin
        JMCEntryNo += 1;
        JMCBuffer.Init();
        JMCBuffer."JMC Model Code" := JMCModelCode;
        JMCBuffer."JMC Entry No." := JMCEntryNo;
    end;

    local procedure SetCalculation(jmcA: Decimal; jmcB: Decimal; jmcC: Decimal; jmcFormula: Text; jmcRaw: Decimal; jmcResult: Decimal)
    begin
        JMCBuffer."JMC Operand A" := jmcA;
        JMCBuffer."JMC Operand B" := jmcB;
        JMCBuffer."JMC Operand C" := jmcC;
        JMCBuffer."JMC Formula" := CopyStr(jmcFormula, 1, MaxStrLen(JMCBuffer."JMC Formula"));
        JMCBuffer."JMC Raw Result" := jmcRaw;
        JMCBuffer."JMC Result" := jmcResult;
        JMCBuffer."JMC Rounding Difference" := jmcResult - jmcRaw;
    end;

    local procedure Differs(jmcFirst: Decimal; jmcSecond: Decimal): Boolean
    begin
        // Amounts are already rounded to 0.01; the tolerance only guards the comparison.
        exit(Abs(jmcFirst - jmcSecond) > 0.000001);
    end;

    local procedure BusinessCode(jmcBusiness: Integer): Code[20]
    begin
        if jmcBusiness = 1 then
            exit('CATERING');
        if jmcBusiness = 2 then
            exit('ALIMENTACION');
        Error(JMCBusinessErr);
    end;

    local procedure BusinessIndex(jmcBusiness: Code[20]): Integer
    begin
        case jmcBusiness of
            'CATERING':
                exit(1);
            'ALIMENTACION':
                exit(2);
        end;
        Error(JMCBusinessErr);
    end;

    var
        JMCBuffer: Record "JMC Cost Calculation Detail" temporary;
        JMCModelCode: Code[20];
        JMCEntryNo: Integer;
        JMCAccounting: array[2] of Decimal;
        JMCProduction: array[2] of Decimal;
        JMCResourceTotal: Decimal;
        JMCDirectPersonnel: array[2] of Decimal;
        JMCAllocated: array[2, 2] of Decimal;
        JMCPending: array[2, 2] of Decimal;
        JMCResourceAllocated: array[2] of Decimal;
        JMCResourcePending: array[2] of Decimal;
        JMCBusinessErr: Label 'The breakdown business must be CATERING or ALIMENTACION.', Comment = 'ESP="El negocio del desglose debe ser CATERING o ALIMENTACION."';
}
