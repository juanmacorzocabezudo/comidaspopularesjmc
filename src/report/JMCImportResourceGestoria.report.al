report 53110 "JMC Import Resource Gestoria"
{
    Caption = 'Import Resource Payroll IDs', Comment = 'ESP="Importar ID Gestoría de recursos"';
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
                    field(PreviewOnly; JMCPreviewOnly)
                    {
                        ApplicationArea = All;
                        Caption = 'Preview Only', Comment = 'ESP="Solo simulación"';
                        ToolTip = 'Specifies whether to check the Excel file without updating resources.', Comment = 'ESP="Especifica si se comprueba el Excel sin actualizar los recursos."';
                    }
                }
            }
        }
    }

    var
        JMCTempExcelBuffer: Record "Excel Buffer" temporary;
        JMCTempResource: Record Resource temporary;
        JMCPreviewOnly: Boolean;
        JMCChangedCount: Integer;
        JMCUnchangedCount: Integer;
        JMCSkippedCount: Integer;
        JMCSelectFileTxt: Label 'Select the resource Excel file', Comment = 'ESP="Seleccione el Excel de recursos"';
        JMCExcelFilterTxt: Label 'Excel files (*.xlsx)|*.xlsx', Comment = 'ESP="Ficheros Excel (*.xlsx)|*.xlsx"';
        JMCSheetNameTok: Label 'Recurso', Locked = true;
        JMCHeadersErr: Label 'The Recurso sheet must contain the resource number and ID Gestoría headers on the same row.', Comment = 'ESP="La hoja Recurso debe contener las cabeceras Nº e ID Gestoría en la misma fila."';
        JMCMissingResourceErr: Label 'Resource %1 in Excel row %2 does not exist. No resources have been updated.', Comment = 'ESP="El recurso %1 de la fila %2 del Excel no existe. No se ha actualizado ningún recurso."';
        JMCDuplicateErr: Label 'Resource %1 occurs more than once in the Excel file. No resources have been updated.', Comment = 'ESP="El recurso %1 aparece más de una vez en el Excel. No se ha actualizado ningún recurso."';
        JMCInvalidIDErr: Label 'The payroll IDs in Excel row %1 are invalid: %2. Use numeric IDs separated by a semicolon, y or o.', Comment = 'ESP="Los ID Gestoría de la fila %1 del Excel no son válidos: %2. Use códigos numéricos separados por punto y coma, y u o."';
        JMCTooLongErr: Label 'The value in Excel row %1 exceeds the maximum length of %2 characters for %3.', Comment = 'ESP="El valor de la fila %1 del Excel supera la longitud máxima de %2 caracteres para %3."';
        JMCPreviewMsg: Label 'Preview completed.\Resources to update: %1\Unchanged: %2\Rows without a payroll ID: %3. No data has been changed.', Comment = 'ESP="Simulación finalizada.\Recursos para actualizar: %1\Sin cambios: %2\Filas sin ID Gestoría: %3. No se han modificado datos."';
        JMCConfirmQst: Label 'Update the payroll IDs of %1 resources using the Excel file? Existing IDs will be replaced. Empty cells will not clear existing IDs.', Comment = 'ESP="¿Desea actualizar los ID Gestoría de %1 recursos a partir del Excel? Se sustituirán los ID existentes. Las celdas vacías no borrarán los ID existentes."';
        JMCCompletedMsg: Label 'Resources updated: %1. Unchanged: %2. Rows without a payroll ID: %3.', Comment = 'ESP="Recursos actualizados: %1. Sin cambios: %2. Filas sin ID Gestoría: %3."';

    trigger OnInitReport()
    begin
        JMCPreviewOnly := true;
    end;

    trigger OnPreReport()
    var
        jmcResource: Record Resource;
        jmcInStream: InStream;
        jmcFileName: Text;
    begin
        if not UploadIntoStream(JMCSelectFileTxt, '', JMCExcelFilterTxt, jmcFileName, jmcInStream) then begin
            CurrReport.Quit();
            exit;
        end;
        JMCTempExcelBuffer.OpenBookStream(jmcInStream, JMCSheetNameTok);
        JMCTempExcelBuffer.ReadSheet();
        JMCTempExcelBuffer.CloseBook();
        LoadResources();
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
        if JMCTempResource.FindSet() then
            repeat
                jmcResource.Get(JMCTempResource."No.");
                if jmcResource."JMC Gestoría ID" <> JMCTempResource."JMC Gestoría ID" then begin
                    jmcResource.Validate("JMC Gestoría ID", JMCTempResource."JMC Gestoría ID");
                    jmcResource.Modify(true);
                end;
            until JMCTempResource.Next() = 0;
        Message(JMCCompletedMsg, JMCChangedCount, JMCUnchangedCount, JMCSkippedCount);
    end;

    local procedure LoadResources()
    var
        jmcResource: Record Resource;
        jmcHeaderRow: Integer;
        jmcNoColumn: Integer;
        jmcIDColumn: Integer;
        jmcLastRow: Integer;
        jmcRow: Integer;
        jmcResourceNo: Text;
        jmcIDs: Text;
    begin
        FindHeaders(jmcHeaderRow, jmcNoColumn, jmcIDColumn);
        JMCTempExcelBuffer.Reset();
        if JMCTempExcelBuffer.FindLast() then
            jmcLastRow := JMCTempExcelBuffer."Row No.";
        for jmcRow := jmcHeaderRow + 1 to jmcLastRow do begin
            jmcResourceNo := GetCellText(jmcRow, jmcNoColumn).Trim();
            jmcIDs := GetCellText(jmcRow, jmcIDColumn).Trim();
            if jmcIDs = '' then begin
                if jmcResourceNo <> '' then
                    JMCSkippedCount += 1;
            end else begin
                if StrLen(jmcResourceNo) > MaxStrLen(jmcResource."No.") then
                    Error(JMCTooLongErr, jmcRow, MaxStrLen(jmcResource."No."), jmcResource.FieldCaption("No."));
                if not jmcResource.Get(jmcResourceNo) then
                    Error(JMCMissingResourceErr, jmcResourceNo, jmcRow);
                if JMCTempResource.Get(jmcResource."No.") then
                    Error(JMCDuplicateErr, jmcResourceNo);
                jmcIDs := NormalizeIDs(jmcIDs, jmcRow);
                if StrLen(jmcIDs) > MaxStrLen(jmcResource."JMC Gestoría ID") then
                    Error(JMCTooLongErr, jmcRow, MaxStrLen(jmcResource."JMC Gestoría ID"), jmcResource.FieldCaption("JMC Gestoría ID"));
                JMCTempResource.Init();
                JMCTempResource."No." := jmcResource."No.";
                JMCTempResource."JMC Gestoría ID" := CopyStr(jmcIDs, 1, MaxStrLen(JMCTempResource."JMC Gestoría ID"));
                JMCTempResource.Insert();
                if jmcResource."JMC Gestoría ID" = JMCTempResource."JMC Gestoría ID" then
                    JMCUnchangedCount += 1
                else
                    JMCChangedCount += 1;
            end;
        end;
    end;

    local procedure FindHeaders(var jmcHeaderRow: Integer; var jmcNoColumn: Integer; var jmcIDColumn: Integer)
    begin
        JMCTempExcelBuffer.Reset();
        if JMCTempExcelBuffer.FindSet() then
            repeat
                if UpperCase(JMCTempExcelBuffer."Cell Value as Text".Trim()) in ['ID GESTORÍA', 'ID GESTORIA'] then begin
                    jmcHeaderRow := JMCTempExcelBuffer."Row No.";
                    jmcIDColumn := JMCTempExcelBuffer."Column No.";
                    break;
                end;
            until JMCTempExcelBuffer.Next() = 0;
        if jmcHeaderRow = 0 then
            Error(JMCHeadersErr);
        JMCTempExcelBuffer.SetRange("Row No.", jmcHeaderRow);
        if JMCTempExcelBuffer.FindSet() then
            repeat
                if UpperCase(JMCTempExcelBuffer."Cell Value as Text".Trim()) in ['Nº', 'NO.'] then
                    jmcNoColumn := JMCTempExcelBuffer."Column No.";
            until JMCTempExcelBuffer.Next() = 0;
        JMCTempExcelBuffer.Reset();
        if jmcNoColumn = 0 then
            Error(JMCHeadersErr);
    end;

    local procedure GetCellText(jmcRow: Integer; jmcColumn: Integer): Text
    begin
        if JMCTempExcelBuffer.Get(jmcRow, jmcColumn) then
            exit(JMCTempExcelBuffer."Cell Value as Text");
        exit('');
    end;

    local procedure NormalizeIDs(jmcValue: Text; jmcRow: Integer): Text
    var
        jmcParts: List of [Text];
        jmcSeen: List of [Text];
        jmcPart: Text;
        jmcResult: Text;
    begin
        jmcParts := UpperCase(jmcValue).Replace(' Y ', ';').Replace(' O ', ';').Split(';');
        foreach jmcPart in jmcParts do begin
            jmcPart := jmcPart.Trim();
            if (jmcPart = '') or (DelChr(jmcPart, '=', '0123456789') <> '') then
                Error(JMCInvalidIDErr, jmcRow, jmcValue);
            if not jmcSeen.Contains(jmcPart) then begin
                jmcSeen.Add(jmcPart);
                if jmcResult <> '' then
                    jmcResult += ';';
                jmcResult += jmcPart;
            end;
        end;
        exit(jmcResult);
    end;
}