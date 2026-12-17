report 53115 "JMC Import G/L Cost Categories"
{
    Caption = 'Import G/L Account Cost Categories', Comment = 'ESP="Importar tipo y clasificación de costes contables"';
    ProcessingOnly = true;
    UsageCategory = Administration;
    ApplicationArea = All;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options', Comment = 'ESP="Opciones"';

                    field(JMCPreviewOnly; JMCPreviewOnly)
                    {
                        ApplicationArea = All;
                        Caption = 'Preview Only', Comment = 'ESP="Solo simulación"';
                        ToolTip = 'Checks the Cuenta sheet and reports how many G/L accounts would change without updating them.', Comment = 'ESP="Comprueba la hoja Cuenta e indica cuántas cuentas contables cambiarían, sin actualizarlas."';
                    }
                }
                group(Information)
                {
                    Caption = 'Information', Comment = 'ESP="Información"';

                    field(JMCImportInformation; JMCImportInformationLbl)
                    {
                        ApplicationArea = All;
                        Editable = false;
                        MultiLine = true;
                        ShowCaption = false;
                    }
                }
            }
        }
    }

    var
        JMCTempExcelBuffer: Record "Excel Buffer" temporary;
        JMCTempGLAccount: Record "G/L Account" temporary;
        JMCPreviewOnly: Boolean;
        JMCChangedCount: Integer;
        JMCUnchangedCount: Integer;
        JMCSkippedCount: Integer;
        JMCSelectFileLbl: Label 'Select the G/L account Excel file', Comment = 'ESP="Seleccione el Excel del plan de cuentas"';
        JMCExcelFilterLbl: Label 'Excel files (*.xlsx)|*.xlsx', Comment = 'ESP="Archivos Excel (*.xlsx)|*.xlsx"';
        JMCSheetNameTok: Label 'Cuenta', Locked = true;
        JMCHeadersErr: Label 'The Cuenta sheet must contain the Nº, Tipo coste and Clasificación del coste columns on the same row.', Comment = 'ESP="La hoja Cuenta debe contener las columnas Nº, Tipo coste y Clasificación del coste en la misma fila."';
        JMCRowMissingAccountErr: Label 'Excel row %1 has cost data but no account number. No accounts have been updated.', Comment = 'ESP="La fila %1 del Excel tiene datos de coste, pero no tiene número de cuenta. No se ha actualizado ninguna cuenta."';
        JMCAccountNotFoundErr: Label 'G/L account %1 from Excel row %2 does not exist. No accounts have been updated.', Comment = 'ESP="La cuenta contable %1 de la fila %2 del Excel no existe. No se ha actualizado ninguna cuenta."';
        JMCDuplicateAccountErr: Label 'G/L account %1 occurs more than once with cost data in the Excel file. No accounts have been updated.', Comment = 'ESP="La cuenta contable %1 aparece más de una vez con datos de coste en el Excel. No se ha actualizado ninguna cuenta."';
        JMCInvalidCostTypeErr: Label 'The cost type "%1" in Excel row %2 is not recognized. Use Fijo, Variable or Semivariable. No accounts have been updated.', Comment = 'ESP="El tipo de coste "%1" de la fila %2 del Excel no se reconoce. Use Fijo, Variable o Semivariable. No se ha actualizado ninguna cuenta."';
        JMCInvalidClassificationErr: Label 'The cost classification "%1" in Excel row %2 is not recognized. Use Coste industrial de fabricación or Coste completo de gestión. No accounts have been updated.', Comment = 'ESP="La clasificación del coste "%1" de la fila %2 del Excel no se reconoce. Use Coste industrial de fabricación o Coste completo de gestión. No se ha actualizado ninguna cuenta."';
        JMCAccountNoTooLongErr: Label 'The account number in Excel row %1 exceeds the maximum length of %2 characters. No accounts have been updated.', Comment = 'ESP="El número de cuenta de la fila %1 del Excel supera la longitud máxima de %2 caracteres. No se ha actualizado ninguna cuenta."';
        JMCConfirmQst: Label 'Update %1 G/L accounts from the Cuenta sheet? Nonblank Excel values will replace the current values. Blank cells will leave the corresponding field unchanged.', Comment = 'ESP="¿Desea actualizar %1 cuentas contables desde la hoja Cuenta? Los valores no vacíos del Excel sustituirán los actuales. Las celdas vacías dejarán sin cambios el campo correspondiente."';
        JMCPreviewMsg: Label 'Preview completed.\Accounts to update: %1\Unchanged: %2\Rows without cost data: %3. No data has been changed.', Comment = 'ESP="Simulación finalizada.\Cuentas que se actualizarían: %1\Sin cambios: %2\Filas sin datos de coste: %3. No se han modificado datos."';
        JMCCompletedMsg: Label 'G/L accounts updated: %1. Unchanged: %2. Rows without cost data: %3.', Comment = 'ESP="Cuentas contables actualizadas: %1. Sin cambios: %2. Filas sin datos de coste: %3."';
        JMCImportInformationLbl: Label 'The report reads the Tipo coste and Clasificación del coste columns from the Cuenta sheet. Only nonblank values are imported. Blank cells preserve the current value. The report validates all rows before making changes.', Comment = 'ESP="El informe lee las columnas Tipo coste y Clasificación del coste de la hoja Cuenta. Solo importa valores no vacíos. Las celdas vacías conservan el valor actual. El informe valida todas las filas antes de realizar cambios."';

    trigger OnInitReport()
    begin
        JMCPreviewOnly := true;
    end;

    trigger OnPreReport()
    var
        jmcInStream: InStream;
        jmcFileName: Text;
    begin
        if not UploadIntoStream(JMCSelectFileLbl, '', JMCExcelFilterLbl, jmcFileName, jmcInStream) then begin
            CurrReport.Quit();
            exit;
        end;

        JMCTempExcelBuffer.OpenBookStream(jmcInStream, JMCSheetNameTok);
        JMCTempExcelBuffer.ReadSheet();
        JMCTempExcelBuffer.CloseBook();
        LoadAccounts();

        if JMCPreviewOnly then begin
            Message(JMCPreviewMsg, JMCChangedCount, JMCUnchangedCount, JMCSkippedCount);
            exit;
        end;
        if JMCChangedCount = 0 then begin
            Message(JMCCompletedMsg, 0, JMCUnchangedCount, JMCSkippedCount);
            exit;
        end;
        if not Confirm(JMCConfirmQst, false, JMCChangedCount) then
            exit;

        UpdateAccounts();
        Message(JMCCompletedMsg, JMCChangedCount, JMCUnchangedCount, JMCSkippedCount);
    end;

    local procedure LoadAccounts()
    var
        jmcGLAccount: Record "G/L Account";
        jmcHeaderRow: Integer;
        jmcNoColumn: Integer;
        jmcCostTypeColumn: Integer;
        jmcClassificationColumn: Integer;
        jmcLastRow: Integer;
        jmcRow: Integer;
        jmcAccountNo: Text;
        jmcCostTypeText: Text;
        jmcClassificationText: Text;
        jmcCostType: Enum "JMC Cost Type";
        jmcCostClassification: Enum "JMC Cost Classification";
    begin
        Clear(JMCTempGLAccount);
        JMCChangedCount := 0;
        JMCUnchangedCount := 0;
        JMCSkippedCount := 0;
        FindHeaders(jmcHeaderRow, jmcNoColumn, jmcCostTypeColumn, jmcClassificationColumn);

        JMCTempExcelBuffer.Reset();
        if JMCTempExcelBuffer.FindLast() then
            jmcLastRow := JMCTempExcelBuffer."Row No.";

        for jmcRow := jmcHeaderRow + 1 to jmcLastRow do begin
            jmcAccountNo := GetCellText(jmcRow, jmcNoColumn).Trim();
            jmcCostTypeText := GetCellText(jmcRow, jmcCostTypeColumn).Trim();
            jmcClassificationText := GetCellText(jmcRow, jmcClassificationColumn).Trim();
            if (jmcCostTypeText = '') and (jmcClassificationText = '') then begin
                if jmcAccountNo <> '' then
                    JMCSkippedCount += 1;
            end else begin
                if jmcAccountNo = '' then
                    Error(JMCRowMissingAccountErr, jmcRow);
                if StrLen(jmcAccountNo) > MaxStrLen(jmcGLAccount."No.") then
                    Error(JMCAccountNoTooLongErr, jmcRow, MaxStrLen(jmcGLAccount."No."));
                if not jmcGLAccount.Get(jmcAccountNo) then
                    Error(JMCAccountNotFoundErr, jmcAccountNo, jmcRow);
                if JMCTempGLAccount.Get(jmcGLAccount."No.") then
                    Error(JMCDuplicateAccountErr, jmcAccountNo);

                JMCTempGLAccount.Init();
                JMCTempGLAccount."No." := jmcGLAccount."No.";
                if jmcCostTypeText <> '' then begin
                    jmcCostType := ParseCostType(jmcCostTypeText, jmcRow);
                    JMCTempGLAccount."JMC Cost Type" := jmcCostType;
                end;
                if jmcClassificationText <> '' then begin
                    jmcCostClassification := ParseCostClassification(jmcClassificationText, jmcRow);
                    JMCTempGLAccount."JMC Cost Classification" := jmcCostClassification;
                end;
                JMCTempGLAccount.Insert();

                if IsAccountChanged(jmcGLAccount, JMCTempGLAccount) then
                    JMCChangedCount += 1
                else
                    JMCUnchangedCount += 1;
            end;
        end;
    end;

    local procedure FindHeaders(var jmcHeaderRow: Integer; var jmcNoColumn: Integer; var jmcCostTypeColumn: Integer; var jmcClassificationColumn: Integer)
    var
        jmcHeaderText: Text;
    begin
        JMCTempExcelBuffer.Reset();
        if JMCTempExcelBuffer.FindSet() then
            repeat
                jmcHeaderText := UpperCase(JMCTempExcelBuffer."Cell Value as Text".Trim());
                if jmcHeaderText in ['Nº', 'N°', 'NO.'] then
                    SetHeaderColumn(jmcHeaderRow, jmcNoColumn, JMCTempExcelBuffer."Row No.", JMCTempExcelBuffer."Column No.");
                if jmcHeaderText = 'TIPO COSTE' then
                    SetHeaderColumn(jmcHeaderRow, jmcCostTypeColumn, JMCTempExcelBuffer."Row No.", JMCTempExcelBuffer."Column No.");
                if jmcHeaderText = 'CLASIFICACIÓN DEL COSTE' then
                    SetHeaderColumn(jmcHeaderRow, jmcClassificationColumn, JMCTempExcelBuffer."Row No.", JMCTempExcelBuffer."Column No.");
            until JMCTempExcelBuffer.Next() = 0;

        if (jmcHeaderRow = 0) or (jmcNoColumn = 0) or (jmcCostTypeColumn = 0) or (jmcClassificationColumn = 0) then
            Error(JMCHeadersErr);

        JMCTempExcelBuffer.Reset();
    end;

    local procedure SetHeaderColumn(var jmcHeaderRow: Integer; var jmcColumn: Integer; jmcRow: Integer; jmcFoundColumn: Integer)
    begin
        if jmcHeaderRow = 0 then
            jmcHeaderRow := jmcRow;
        if jmcHeaderRow <> jmcRow then
            Error(JMCHeadersErr);
        if jmcColumn <> 0 then
            Error(JMCHeadersErr);
        jmcColumn := jmcFoundColumn;
    end;

    local procedure GetCellText(jmcRow: Integer; jmcColumn: Integer): Text
    begin
        if JMCTempExcelBuffer.Get(jmcRow, jmcColumn) then
            exit(JMCTempExcelBuffer."Cell Value as Text");
        exit('');
    end;

    local procedure ParseCostType(jmcValue: Text; jmcRow: Integer): Enum "JMC Cost Type"
    var
        jmcCostType: Enum "JMC Cost Type";
    begin
        case UpperCase(jmcValue) of
            'FIJO':
                exit(jmcCostType::Fixed);
            'VARIABLE':
                exit(jmcCostType::Variable);
            'SEMIVARIABLE':
                exit(jmcCostType::Semivariable);
            else
                Error(JMCInvalidCostTypeErr, jmcValue, jmcRow);
        end;
    end;

    local procedure ParseCostClassification(jmcValue: Text; jmcRow: Integer): Enum "JMC Cost Classification"
    var
        jmcCostClassification: Enum "JMC Cost Classification";
    begin
        case UpperCase(jmcValue) of
            'COSTE INDUSTRIAL DE FABRICACIÓN':
                exit(jmcCostClassification::"Industrial Manufacturing Cost");
            'COSTE COMPLETO DE GESTIÓN':
                exit(jmcCostClassification::"Full Management Cost");
            else
                Error(JMCInvalidClassificationErr, jmcValue, jmcRow);
        end;
    end;

    local procedure IsAccountChanged(jmcGLAccount: Record "G/L Account"; jmcImportedGLAccount: Record "G/L Account" temporary): Boolean
    begin
        exit(((jmcImportedGLAccount."JMC Cost Type" <> jmcImportedGLAccount."JMC Cost Type"::" ") and
              (jmcGLAccount."JMC Cost Type" <> jmcImportedGLAccount."JMC Cost Type")) or
             ((jmcImportedGLAccount."JMC Cost Classification" <> jmcImportedGLAccount."JMC Cost Classification"::" ") and
              (jmcGLAccount."JMC Cost Classification" <> jmcImportedGLAccount."JMC Cost Classification")));
    end;

    local procedure UpdateAccounts()
    var
        jmcGLAccount: Record "G/L Account";
    begin
        JMCChangedCount := 0;
        JMCUnchangedCount := 0;
        if JMCTempGLAccount.FindSet() then
            repeat
                jmcGLAccount.Get(JMCTempGLAccount."No.");
                if IsAccountChanged(jmcGLAccount, JMCTempGLAccount) then begin
                    if JMCTempGLAccount."JMC Cost Type" <> JMCTempGLAccount."JMC Cost Type"::" " then
                        jmcGLAccount.Validate("JMC Cost Type", JMCTempGLAccount."JMC Cost Type");
                    if JMCTempGLAccount."JMC Cost Classification" <> JMCTempGLAccount."JMC Cost Classification"::" " then
                        jmcGLAccount.Validate("JMC Cost Classification", JMCTempGLAccount."JMC Cost Classification");
                    jmcGLAccount.Modify(true);
                    JMCChangedCount += 1;
                end else
                    JMCUnchangedCount += 1;
            until JMCTempGLAccount.Next() = 0;
    end;
}
