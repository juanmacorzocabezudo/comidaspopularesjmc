codeunit 53151 "JMC Payroll Reconciliation"
{
    Permissions = tabledata "JMC Payroll Import Entry" = R,
                  tabledata "JMC Payroll Import Line" = R,
                  tabledata "JMC Payroll Posting Detail" = R,
                  tabledata "JMC Payroll Ledger Link" = R,
                  tabledata "Gen. Journal Line" = R;

    procedure GetAccountTotals(jmcImportNo: Integer; var jmcTotals: Record "JMC Payroll Account Buffer" temporary)
    var
        jmcEntry: Record "JMC Payroll Import Entry";
        jmcAccount: Record "G/L Account";
    begin
        jmcTotals.Reset();
        jmcTotals.DeleteAll();
        if jmcImportNo = 0 then
            exit;
        jmcEntry.SetRange("JMC Import No.", jmcImportNo);
        if jmcEntry.FindSet() then
            repeat
                if not jmcTotals.Get(jmcEntry."JMC G/L Account No.") then begin
                    jmcTotals.Init();
                    jmcTotals."JMC G/L Account No." := jmcEntry."JMC G/L Account No.";
                    if jmcAccount.Get(jmcEntry."JMC G/L Account No.") then
                        jmcTotals."JMC G/L Account Name" := jmcAccount.Name;
                    jmcTotals.Insert();
                end;
                jmcTotals."JMC Amount" += jmcEntry."JMC Amount";
                jmcTotals.Modify();
            until jmcEntry.Next() = 0;
        if jmcTotals.FindSet(true) then
            repeat
                if jmcTotals."JMC Amount" = 0 then
                    jmcTotals.Delete()
                else begin
                    if jmcTotals."JMC Amount" > 0 then
                        jmcTotals."JMC Debit Amount" := jmcTotals."JMC Amount"
                    else
                        jmcTotals."JMC Credit Amount" := -jmcTotals."JMC Amount";
                    jmcTotals.Modify();
                end;
            until jmcTotals.Next() = 0;
    end;

    procedure VerifyPostedImport(jmcHeader: Record "JMC Payroll Import Header")
    var
        jmcTotals: Record "JMC Payroll Account Buffer" temporary;
        jmcGLEntry: Record "G/L Entry";
        jmcJournalLine: Record "Gen. Journal Line";
        jmcDetail: Record "JMC Payroll Posting Detail";
        jmcProposal: Record "JMC Payroll Import Entry";
        jmcPayrollLine: Record "JMC Payroll Import Line";
        jmcMismatchErr: Label 'Payroll import %1 cannot be reconciled with its posted entries or resource detail. Review the journal and G/L entries before continuing.', Comment = 'ESP="No se puede conciliar la importación de nóminas %1 con sus movimientos registrados o su detalle por recurso. Revise el diario y los movimientos contables antes de continuar."';
    begin
        if not jmcHeader."JMC Payroll Trace Enabled" then
            Error(jmcMismatchErr, jmcHeader."JMC No.");

        jmcJournalLine.SetRange("JMC Payroll Import No.", jmcHeader."JMC No.");
        if not jmcJournalLine.IsEmpty() then
            Error(jmcMismatchErr, jmcHeader."JMC No.");

        GetAccountTotals(jmcHeader."JMC No.", jmcTotals);
        if jmcTotals.IsEmpty() then
            Error(jmcMismatchErr, jmcHeader."JMC No.");
        jmcGLEntry.SetRange("JMC Payroll Import No.", jmcHeader."JMC No.");
        if jmcGLEntry.FindSet() then
            repeat
                if jmcGLEntry.Reversed or (jmcGLEntry."JMC Resource No." <> '') or
                   (jmcGLEntry."Posting Date" <> jmcHeader."JMC Date To") or
                   not jmcTotals.Get(jmcGLEntry."G/L Account No.")
                then
                    Error(jmcMismatchErr, jmcHeader."JMC No.");
                if jmcTotals."JMC Amount" <> jmcGLEntry.Amount then
                    Error(jmcMismatchErr, jmcHeader."JMC No.");
                jmcTotals.Delete();
            until jmcGLEntry.Next() = 0;
        if not jmcTotals.IsEmpty() then
            Error(jmcMismatchErr, jmcHeader."JMC No.");

        jmcProposal.SetRange("JMC Import No.", jmcHeader."JMC No.");
        jmcDetail.SetRange("JMC Import No.", jmcHeader."JMC No.");
        if jmcProposal.Count() <> jmcDetail.Count() then
            Error(jmcMismatchErr, jmcHeader."JMC No.");
        if jmcProposal.FindSet() then
            repeat
                if not jmcDetail.Get(jmcProposal."JMC Import No.", jmcProposal."JMC Import Line No.", jmcProposal."JMC Line No.") then
                    Error(jmcMismatchErr, jmcHeader."JMC No.");
                if not jmcPayrollLine.Get(jmcProposal."JMC Import No.", jmcProposal."JMC Import Line No.") then
                    Error(jmcMismatchErr, jmcHeader."JMC No.");
                if (jmcDetail."JMC Resource No." <> jmcPayrollLine."JMC Resource No.") or
                   (jmcDetail."JMC G/L Account No." <> jmcProposal."JMC G/L Account No.") or
                   (jmcDetail."JMC Posting Date" <> jmcPayrollLine."JMC Posting Date") or
                   (jmcDetail."JMC Amount" <> jmcProposal."JMC Amount")
                then
                    Error(jmcMismatchErr, jmcHeader."JMC No.");
            until jmcProposal.Next() = 0;
    end;

    procedure VerifyHistoricalImport(jmcHeader: Record "JMC Payroll Import Header")
    var
        jmcTotals: Record "JMC Payroll Account Buffer" temporary;
        jmcDetail: Record "JMC Payroll Posting Detail";
        jmcLink: Record "JMC Payroll Ledger Link";
        jmcGLEntry: Record "G/L Entry";
        jmcMismatchErr: Label 'Payroll import %1 cannot be reconciled with its linked G/L entries. Select complete, unreversed entries and match the resource detail totals for each account.', Comment = 'ESP="No se puede conciliar la importación de nóminas %1 con sus movimientos contables vinculados. Seleccione movimientos completos sin reversión y cuadre los totales del detalle por recurso para cada cuenta."';
    begin
        jmcHeader.TestField("JMC Historical", true);
        jmcDetail.SetRange("JMC Import No.", jmcHeader."JMC No.");
        if not jmcDetail.FindSet() then
            Error(jmcMismatchErr, jmcHeader."JMC No.");
        repeat
            if not jmcTotals.Get(jmcDetail."JMC G/L Account No.") then begin
                jmcTotals.Init();
                jmcTotals."JMC G/L Account No." := jmcDetail."JMC G/L Account No.";
                jmcTotals.Insert();
            end;
            jmcTotals."JMC Amount" += jmcDetail."JMC Amount";
            jmcTotals.Modify();
        until jmcDetail.Next() = 0;
        jmcLink.SetRange("JMC Import No.", jmcHeader."JMC No.");
        if not jmcLink.FindSet() then
            Error(jmcMismatchErr, jmcHeader."JMC No.");
        repeat
            jmcGLEntry.Get(jmcLink."JMC G/L Entry No.");
            if jmcGLEntry.Reversed or (jmcGLEntry."JMC Payroll Import No." <> 0) or
               not jmcTotals.Get(jmcGLEntry."G/L Account No.")
            then
                Error(jmcMismatchErr, jmcHeader."JMC No.");
            jmcTotals."JMC Amount" -= jmcGLEntry.Amount;
            jmcTotals.Modify();
        until jmcLink.Next() = 0;
        jmcTotals.SetFilter("JMC Amount", '<>%1', 0);
        if not jmcTotals.IsEmpty() then
            Error(jmcMismatchErr, jmcHeader."JMC No.");
    end;
}
