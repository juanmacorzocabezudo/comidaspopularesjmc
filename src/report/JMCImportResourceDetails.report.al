report 53117 "JMC Import Resource Details"
{
    Caption = 'Update Resources from Excel', Comment = 'ESP="Actualizar recursos desde Excel"';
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
                        ToolTip = 'Checks the file without changing resources or departments.', Comment = 'ESP="Comprueba el archivo sin modificar recursos ni departamentos."';
                    }
                }
            }
        }
    }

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
        JMCTempExcel.OpenBookStream(jmcInStream, JMCSheetTok);
        JMCTempExcel.ReadSheet();
        JMCTempExcel.CloseBook();
        LoadResources();
        if JMCMissingCount > 0 then
            Message(JMCMissingMsg, JMCMissingCount, JMCMissingResources);
        if JMCPreviewOnly then begin
            Message(JMCPreviewMsg, JMCChangedCount, JMCUnchangedCount, JMCMissingCount, JMCTempDepartment.Count());
            exit;
        end;
        if (JMCChangedCount = 0) and (JMCTempDepartment.Count() = 0) then begin
            Message(JMCCompletedMsg, 0, JMCUnchangedCount, JMCMissingCount, 0);
            exit;
        end;
        if not Confirm(JMCConfirmQst, false, JMCChangedCount, JMCMissingCount, JMCTempDepartment.Count()) then
            exit;
        UpdateResources();
        Message(JMCCompletedMsg, JMCChangedCount, JMCUnchangedCount, JMCMissingCount, JMCCreatedDepartments);
    end;

    local procedure LoadResources()
    var
        jmcResource: Record Resource;
        jmcDepartment: Record "JMC Resource Department";
        jmcIDImport: Report "JMC Import Resource Gestoria";
        jmcSeen: Dictionary of [Code[20], Boolean];
        jmcNo: Text;
        jmcID: Text;
        jmcCostType: Text;
        jmcDepartmentText: Text;
        jmcTask: Text;
        jmcBlocked: Text;
        jmcRow: Integer;
        jmcLastRow: Integer;
        jmcCode: Code[20];
    begin
        FindHeaders();
        JMCTempExcel.Reset();
        if JMCTempExcel.FindLast() then
            jmcLastRow := JMCTempExcel."Row No.";
        for jmcRow := JMCHeaderRow + 1 to jmcLastRow do begin
            jmcNo := GetCellText(jmcRow, JMCNoColumn);
            jmcID := GetCellText(jmcRow, JMCIDColumn);
            jmcCostType := GetCellText(jmcRow, JMCCostTypeColumn);
            jmcDepartmentText := GetCellText(jmcRow, JMCDepartmentColumn);
            jmcTask := GetCellText(jmcRow, JMCTaskColumn);
            jmcBlocked := GetCellText(jmcRow, JMCBlockedColumn);
            if (jmcNo <> '') or (jmcID <> '') or (jmcCostType <> '') or (jmcDepartmentText <> '') or (jmcTask <> '') or (jmcBlocked <> '') then begin
                if jmcNo = '' then
                    Error(JMCMissingNoErr, jmcRow);
                CheckLength(jmcNo, MaxStrLen(jmcResource."No."), jmcRow, jmcResource.FieldCaption("No."));
                jmcCode := jmcNo;
                if jmcSeen.ContainsKey(jmcCode) then
                    Error(JMCDuplicateErr, jmcCode, jmcRow);
                jmcSeen.Add(jmcCode, true);
                if not jmcResource.Get(jmcCode) then begin
                    JMCMissingCount += 1;
                    if JMCMissingResources <> '' then
                        JMCMissingResources += ', ';
                    JMCMissingResources += Format(jmcCode);
                end else begin
                    JMCTempResource := jmcResource;
                    if jmcID <> '' then begin
                        jmcID := jmcIDImport.NormalizeIDs(jmcID, jmcRow);
                        CheckLength(jmcID, MaxStrLen(jmcResource."JMC Gestoría ID"), jmcRow, jmcResource.FieldCaption("JMC Gestoría ID"));
                        JMCTempResource."JMC Gestoría ID" := CopyStr(jmcID, 1, MaxStrLen(JMCTempResource."JMC Gestoría ID"));
                    end;
                    if jmcCostType <> '' then
                        case UpperCase(jmcCostType) of
                            'FIJO':
                                JMCTempResource."JMC Cost Type" := JMCTempResource."JMC Cost Type"::Fixed;
                            'VARIABLE':
                                JMCTempResource."JMC Cost Type" := JMCTempResource."JMC Cost Type"::Variable;
                            else
                                Error(JMCInvalidValueErr, jmcRow, jmcResource.FieldCaption("JMC Cost Type"), jmcCostType);
                        end;
                    if jmcDepartmentText <> '' then begin
                        CheckLength(jmcDepartmentText, MaxStrLen(jmcResource."JMC Department Code"), jmcRow, jmcResource.FieldCaption("JMC Department Code"));
                        JMCTempResource."JMC Department Code" := jmcDepartmentText;
                        if not jmcDepartment.Get(JMCTempResource."JMC Department Code") and not JMCTempDepartment.Get(JMCTempResource."JMC Department Code") then begin
                            JMCTempDepartment.Init();
                            JMCTempDepartment."JMC Code" := JMCTempResource."JMC Department Code";
                            JMCTempDepartment."JMC Description" := JMCTempResource."JMC Department Code";
                            JMCTempDepartment.Insert();
                        end;
                    end;
                    if jmcSeen.Count() = 0 then
                        Error(JMCNoResourcesErr);
                    if jmcTask <> '' then begin
                        CheckLength(jmcTask, MaxStrLen(jmcResource."JMC Task"), jmcRow, jmcResource.FieldCaption("JMC Task"));
                        JMCTempResource."JMC Task" := CopyStr(jmcTask, 1, MaxStrLen(JMCTempResource."JMC Task"));
                    end;
                    if jmcBlocked <> '' then
                        case UpperCase(jmcBlocked) of
                            'TRUE', 'YES', 'SÍ', 'SI', '1':
                                JMCTempResource.Blocked := true;
                            'FALSE', 'NO', '0':
                                JMCTempResource.Blocked := false;
                            else
                                Error(JMCInvalidValueErr, jmcRow, jmcResource.FieldCaption(Blocked), jmcBlocked);
                        end;
                    JMCTempResource.Insert();
                    JMCResourceRows.Add(jmcCode, jmcRow);
                    if IsChanged(jmcResource, JMCTempResource) then
                        JMCChangedCount += 1
                    else
                        JMCUnchangedCount += 1;
                end;
            end;
        end;
    end;

    local procedure FindHeaders()
    var
        jmcHeader: Text;
    begin
        JMCTempExcel.Reset();
        if JMCTempExcel.FindSet() then
            repeat
                jmcHeader := UpperCase(JMCTempExcel."Cell Value as Text".Trim());
                if jmcHeader in ['ID GESTORÍA', 'ID GESTORIA'] then begin
                    JMCHeaderRow := JMCTempExcel."Row No.";
                    break;
                end;
            until JMCTempExcel.Next() = 0;
        if JMCHeaderRow = 0 then
            Error(JMCHeadersErr);
        JMCTempExcel.SetRange("Row No.", JMCHeaderRow);
        if JMCTempExcel.FindSet() then
            repeat
                jmcHeader := UpperCase(JMCTempExcel."Cell Value as Text".Trim());
                case jmcHeader of
                    'Nº', 'N°', 'NO.':
                        SetHeader(JMCNoColumn, JMCTempExcel."Column No.");
                    'ID GESTORÍA', 'ID GESTORIA':
                        SetHeader(JMCIDColumn, JMCTempExcel."Column No.");
                    'TIPO COSTE':
                        SetHeader(JMCCostTypeColumn, JMCTempExcel."Column No.");
                    'DEPARTAMENTO':
                        SetHeader(JMCDepartmentColumn, JMCTempExcel."Column No.");
                    'TAREA':
                        SetHeader(JMCTaskColumn, JMCTempExcel."Column No.");
                    'BLOQUEADO':
                        if JMCBlockedColumn = 0 then
                            JMCBlockedColumn := JMCTempExcel."Column No.";
                end;
            until JMCTempExcel.Next() = 0;
        JMCTempExcel.Reset();
        if (JMCNoColumn = 0) or (JMCIDColumn = 0) or (JMCCostTypeColumn = 0) or (JMCDepartmentColumn = 0) or (JMCTaskColumn = 0) or (JMCBlockedColumn = 0) then
            Error(JMCHeadersErr);
    end;

    local procedure SetHeader(var jmcColumn: Integer; jmcValue: Integer)
    begin
        if jmcColumn <> 0 then
            Error(JMCHeadersErr);
        jmcColumn := jmcValue;
    end;

    local procedure GetCellText(jmcRow: Integer; jmcColumn: Integer): Text
    begin
        if JMCTempExcel.Get(jmcRow, jmcColumn) then
            exit(JMCTempExcel."Cell Value as Text".Trim());
        exit('');
    end;

    local procedure CheckLength(jmcValue: Text; jmcMaxLength: Integer; jmcRow: Integer; jmcField: Text)
    begin
        if StrLen(jmcValue) > jmcMaxLength then
            Error(JMCTooLongErr, jmcRow, jmcField, jmcMaxLength);
    end;

    local procedure IsChanged(jmcResource: Record Resource; jmcImported: Record Resource): Boolean
    begin
        exit((jmcResource."JMC Gestoría ID" <> jmcImported."JMC Gestoría ID") or
             (jmcResource."JMC Cost Type" <> jmcImported."JMC Cost Type") or
             (jmcResource."JMC Department Code" <> jmcImported."JMC Department Code") or
             (jmcResource."JMC Task" <> jmcImported."JMC Task") or
             (jmcResource.Blocked <> jmcImported.Blocked));
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure UpdateResources()
    var
        jmcResource: Record Resource;
        jmcOriginalResource: Record Resource;
        jmcDepartment: Record "JMC Resource Department";
        jmcRow: Integer;
    begin
        JMCChangedCount := 0;
        JMCUnchangedCount := 0;
        jmcDepartment.LockTable();
        if JMCTempDepartment.FindSet() then
            repeat
                if not jmcDepartment.Get(JMCTempDepartment."JMC Code") then begin
                    jmcDepartment.Init();
                    jmcDepartment."JMC Code" := JMCTempDepartment."JMC Code";
                    jmcDepartment."JMC Description" := JMCTempDepartment."JMC Description";
                    jmcDepartment.Insert(true);
                    JMCCreatedDepartments += 1;
                end;
            until JMCTempDepartment.Next() = 0;
        jmcResource.LockTable();
        if JMCTempResource.FindSet() then
            repeat
                jmcResource.Get(JMCTempResource."No.");
                jmcOriginalResource := jmcResource;
                jmcRow := JMCResourceRows.Get(jmcResource."No.");
                if (GetCellText(jmcRow, JMCIDColumn) <> '') and (jmcResource."JMC Gestoría ID" <> JMCTempResource."JMC Gestoría ID") then
                    jmcResource.Validate("JMC Gestoría ID", JMCTempResource."JMC Gestoría ID");
                if (GetCellText(jmcRow, JMCCostTypeColumn) <> '') and (jmcResource."JMC Cost Type" <> JMCTempResource."JMC Cost Type") then
                    jmcResource.Validate("JMC Cost Type", JMCTempResource."JMC Cost Type");
                if (GetCellText(jmcRow, JMCDepartmentColumn) <> '') and (jmcResource."JMC Department Code" <> JMCTempResource."JMC Department Code") then
                    jmcResource.Validate("JMC Department Code", JMCTempResource."JMC Department Code");
                if (GetCellText(jmcRow, JMCTaskColumn) <> '') and (jmcResource."JMC Task" <> JMCTempResource."JMC Task") then
                    jmcResource.Validate("JMC Task", JMCTempResource."JMC Task");
                if (GetCellText(jmcRow, JMCBlockedColumn) <> '') and (jmcResource.Blocked <> JMCTempResource.Blocked) then
                    jmcResource.Validate(Blocked, JMCTempResource.Blocked);
                if IsChanged(jmcOriginalResource, jmcResource) then begin
                    jmcResource.Modify(true);
                    JMCChangedCount += 1;
                end else
                    JMCUnchangedCount += 1;
            until JMCTempResource.Next() = 0;
    end;

    var
        JMCTempExcel: Record "Excel Buffer" temporary;
        JMCTempResource: Record Resource temporary;
        JMCTempDepartment: Record "JMC Resource Department" temporary;
        JMCResourceRows: Dictionary of [Code[20], Integer];
        JMCPreviewOnly: Boolean;
        JMCHeaderRow: Integer;
        JMCNoColumn: Integer;
        JMCIDColumn: Integer;
        JMCCostTypeColumn: Integer;
        JMCDepartmentColumn: Integer;
        JMCTaskColumn: Integer;
        JMCBlockedColumn: Integer;
        JMCChangedCount: Integer;
        JMCUnchangedCount: Integer;
        JMCMissingCount: Integer;
        JMCCreatedDepartments: Integer;
        JMCMissingResources: Text;
        JMCSelectFileLbl: Label 'Select the resource Excel file', Comment = 'ESP="Seleccione el Excel de recursos"';
        JMCExcelFilterLbl: Label 'Excel files (*.xlsx)|*.xlsx', Comment = 'ESP="Archivos Excel (*.xlsx)|*.xlsx"';
        JMCSheetTok: Label 'Recurso', Locked = true;
        JMCHeadersErr: Label 'The Recurso sheet must contain Nº, ID Gestoría, Tipo coste, Departamento, Tarea and Bloqueado headers on the same row.', Comment = 'ESP="La hoja Recurso debe contener las cabeceras Nº, ID Gestoría, Tipo coste, Departamento, Tarea y Bloqueado en la misma fila."';
        JMCMissingNoErr: Label 'Excel row %1 has data but no resource number. No resources were updated.', Comment = 'ESP="La fila %1 del Excel tiene datos pero no número de recurso. No se ha actualizado ningún recurso."';
        JMCNoResourcesErr: Label 'The Recurso sheet contains no resource rows. No resources were updated.', Comment = 'ESP="La hoja Recurso no contiene filas de recursos. No se ha actualizado ningún recurso."';
        JMCDuplicateErr: Label 'Resource %1 is duplicated in Excel row %2. No resources were updated.', Comment = 'ESP="El recurso %1 está duplicado en la fila %2 del Excel. No se ha actualizado ningún recurso."';
        JMCTooLongErr: Label 'Excel row %1: %2 exceeds %3 characters. No resources were updated.', Comment = 'ESP="Fila %1 del Excel: %2 supera los %3 caracteres. No se ha actualizado ningún recurso."';
        JMCInvalidValueErr: Label 'Excel row %1: value %3 is invalid for %2. No resources were updated.', Comment = 'ESP="Fila %1 del Excel: el valor %3 no es válido para %2. No se ha actualizado ningún recurso."';
        JMCMissingMsg: Label '%1 resources do not exist and will be skipped: %2', Comment = 'ESP="Se omitirán %1 recursos que no existen: %2"';
        JMCPreviewMsg: Label 'Preview completed.\Resources to update: %1\Unchanged: %2\Missing: %3\Departments to create: %4. No data has been changed.', Comment = 'ESP="Simulación finalizada.\Recursos para actualizar: %1\Sin cambios: %2\No encontrados: %3\Departamentos por crear: %4. No se han modificado datos."';
        JMCConfirmQst: Label 'Update %1 resources, skip %2 missing resources and create up to %3 departments? Nonblank values replace existing values, including blocked status. Blank cells preserve existing values.', Comment = 'ESP="¿Desea actualizar %1 recursos, omitir %2 recursos no encontrados y crear hasta %3 departamentos? Los valores no vacíos sustituirán los actuales, incluido el estado de bloqueo. Las celdas vacías conservarán los valores existentes."';
        JMCCompletedMsg: Label 'Resources updated: %1. Unchanged: %2. Missing: %3. Departments created: %4.', Comment = 'ESP="Recursos actualizados: %1. Sin cambios: %2. No encontrados: %3. Departamentos creados: %4."';
}
