codeunit 53152 "JMC Payroll History Upgrade"
{
    Subtype = Upgrade;
    Permissions = tabledata "JMC Payroll History Entry" = r,
                  tabledata "JMC Payroll Posting Detail" = ri;

    trigger OnUpgradePerCompany()
    var
        jmcHistory: Record "JMC Payroll History Entry";
        jmcDetail: Record "JMC Payroll Posting Detail";
        jmcHeader: Record "JMC Payroll Import Header";
        jmcUpgradeTag: Codeunit "Upgrade Tag";
        jmcInvalidation: Codeunit "JMC Payroll Cost Invalidation";
        jmcMigrated: Boolean;
        jmcTagLbl: Label 'JMC-PayrollHistoryToResourceDetail-20261222', Locked = true;
        jmcConflictErr: Label 'Cannot migrate payroll import %1: its existing resource detail conflicts with historical entry %2, %3.', Comment = 'ESP="No se puede migrar la importación de nóminas %1: su detalle por recurso existente entra en conflicto con el movimiento histórico %2, %3."';
        jmcCountErr: Label 'Cannot migrate payroll import %1: the historical and resource detail entry counts do not match.', Comment = 'ESP="No se puede migrar la importación de nóminas %1: el número de movimientos históricos y del detalle por recurso no coincide."';
    begin
        if jmcUpgradeTag.HasUpgradeTag(jmcTagLbl) then
            exit;
        if jmcHistory.FindSet() then
            repeat
                jmcMigrated := true;
                jmcHeader.Get(jmcHistory."JMC Import No.");
                jmcHeader.TestField("JMC Historical", true);
                jmcHeader.TestField("JMC Status", jmcHeader."JMC Status"::"History Archived");
                if jmcDetail.Get(jmcHistory."JMC Import No.", jmcHistory."JMC Import Line No.", jmcHistory."JMC Line No.") then begin
                    if (jmcDetail."JMC Posting Date" <> jmcHistory."JMC Posting Date") or
                       (jmcDetail."JMC Resource No." <> jmcHistory."JMC Resource No.") or
                       (jmcDetail."JMC G/L Account No." <> jmcHistory."JMC G/L Account No.") or
                       (jmcDetail."JMC Concept Type" <> jmcHistory."JMC Concept Type") or
                       (jmcDetail."JMC Description" <> jmcHistory."JMC Description") or
                       (jmcDetail."JMC Amount" <> jmcHistory."JMC Amount") or
                       (jmcDetail."JMC Debit Amount" <> jmcHistory."JMC Debit Amount") or
                       (jmcDetail."JMC Credit Amount" <> jmcHistory."JMC Credit Amount") or
                       (jmcDetail."JMC Gestoría ID" <> jmcHistory."JMC Gestoría ID") or
                       (jmcDetail."JMC Pay Type" <> jmcHistory."JMC Pay Type") or
                       (jmcDetail."JMC Source Column" <> jmcHistory."JMC Source Column") or
                       (jmcDetail."JMC Global Dimension 1 Code" <> jmcHistory."JMC Global Dimension 1 Code") or
                       (jmcDetail."JMC Global Dimension 2 Code" <> jmcHistory."JMC Global Dimension 2 Code") or
                       (jmcDetail."JMC Document No." <> '')
                    then
                        Error(jmcConflictErr, jmcHistory."JMC Import No.", jmcHistory."JMC Import Line No.", jmcHistory."JMC Line No.");
                end else begin
                    jmcDetail.Init();
                    jmcDetail."JMC Import No." := jmcHistory."JMC Import No.";
                    jmcDetail."JMC Import Line No." := jmcHistory."JMC Import Line No.";
                    jmcDetail."JMC Entry Line No." := jmcHistory."JMC Line No.";
                    jmcDetail."JMC Posting Date" := jmcHistory."JMC Posting Date";
                    jmcDetail."JMC Resource No." := jmcHistory."JMC Resource No.";
                    jmcDetail."JMC G/L Account No." := jmcHistory."JMC G/L Account No.";
                    jmcDetail."JMC Concept Type" := jmcHistory."JMC Concept Type";
                    jmcDetail."JMC Description" := jmcHistory."JMC Description";
                    jmcDetail."JMC Amount" := jmcHistory."JMC Amount";
                    jmcDetail."JMC Debit Amount" := jmcHistory."JMC Debit Amount";
                    jmcDetail."JMC Credit Amount" := jmcHistory."JMC Credit Amount";
                    jmcDetail."JMC Gestoría ID" := jmcHistory."JMC Gestoría ID";
                    jmcDetail."JMC Pay Type" := jmcHistory."JMC Pay Type";
                    jmcDetail."JMC Source Column" := jmcHistory."JMC Source Column";
                    jmcDetail."JMC Global Dimension 1 Code" := jmcHistory."JMC Global Dimension 1 Code";
                    jmcDetail."JMC Global Dimension 2 Code" := jmcHistory."JMC Global Dimension 2 Code";
                    jmcDetail.Insert();
                end;
            until jmcHistory.Next() = 0;
        jmcHeader.SetRange("JMC Historical", true);
        jmcHeader.SetRange("JMC Status", jmcHeader."JMC Status"::"History Archived");
        if jmcHeader.FindSet() then
            repeat
                jmcHistory.SetRange("JMC Import No.", jmcHeader."JMC No.");
                jmcDetail.SetRange("JMC Import No.", jmcHeader."JMC No.");
                if jmcHistory.IsEmpty() or (jmcHistory.Count() <> jmcDetail.Count()) then
                    Error(jmcCountErr, jmcHeader."JMC No.");
            until jmcHeader.Next() = 0;
        if jmcMigrated then
            jmcInvalidation.Invalidate();
        jmcUpgradeTag.SetUpgradeTag(jmcTagLbl);
    end;
}
