report 53116 "JMC Seed Item Business Line"
{
    Caption = 'Fill Item LINEA (Test)', Comment = 'ESP="Completar LINEA de productos (pruebas)"';
    UsageCategory = Tasks;
    ApplicationArea = All;
    ProcessingOnly = true;

    dataset
    {
        dataitem(JMCItem; Item)
        {
            DataItemTableView = sorting("No.");
            RequestFilterFields = "No.", Description;

            trigger OnAfterGetRecord()
            var
                jmcDefaultDimension: Record "Default Dimension";
            begin
                if jmcDefaultDimension.Get(Database::Item, JMCItem."No.", 'LINEA') then begin
                    if jmcDefaultDimension."Dimension Value Code" <> '' then begin
                        JMCPreservedCount += 1;
                        exit;
                    end;
                    jmcDefaultDimension.Validate("Dimension Value Code", 'ALIMENTACION');
                    jmcDefaultDimension.Modify(true);
                end else begin
                    jmcDefaultDimension.Init();
                    jmcDefaultDimension.Validate("Table ID", Database::Item);
                    jmcDefaultDimension.Validate("No.", JMCItem."No.");
                    jmcDefaultDimension.Validate("Dimension Code", 'LINEA');
                    jmcDefaultDimension.Validate("Dimension Value Code", 'ALIMENTACION');
                    jmcDefaultDimension.Insert(true);
                end;
                JMCUpdatedCount += 1;
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options', Comment = 'ESP="Opciones"';
                    field(JMCConfirmTestData; JMCConfirmTestData)
                    {
                        ApplicationArea = All;
                        Caption = 'Confirm Test Data Update', Comment = 'ESP="Confirmar actualización de datos de pruebas"';
                        ToolTip = 'Assigns ALIMENTACION to filtered items whose default LINEA dimension is missing or blank, including blocked items. Existing nonblank values are preserved. Clear item filters to process all items. No documents or ledger entries are changed.', Comment = 'ESP="Asigna ALIMENTACION a los productos filtrados cuya dimensión predeterminada LINEA no exista o esté vacía, incluidos los bloqueados. Conserva los valores informados. Quite los filtros para procesar todos los productos. No modifica documentos ni movimientos."';
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            JMCConfirmTestData := false;
        end;
    }

    trigger OnPreReport()
    var
        jmcEnvironmentInformation: Codeunit "Environment Information";
        jmcDimension: Record Dimension;
        jmcDimensionValue: Record "Dimension Value";
        jmcDefaultDimension: Record "Default Dimension";
    begin
        if jmcEnvironmentInformation.IsProduction() then
            Error(JMCProductionErr);
        if not JMCConfirmTestData then
            Error(JMCConfirmationErr);
        jmcDimension.Get('LINEA');
        jmcDimension.TestField(Blocked, false);
        jmcDimensionValue.Get('LINEA', 'ALIMENTACION');
        jmcDimensionValue.TestField(Blocked, false);
        jmcDimensionValue.TestField("Dimension Value Type", jmcDimensionValue."Dimension Value Type"::Standard);
        jmcDefaultDimension.LockTable();
        JMCUpdatedCount := 0;
        JMCPreservedCount := 0;
    end;

    trigger OnPostReport()
    begin
        Message(JMCCompletedMsg, JMCUpdatedCount, JMCPreservedCount);
    end;

    var
        JMCConfirmTestData: Boolean;
        JMCUpdatedCount: Integer;
        JMCPreservedCount: Integer;
        JMCProductionErr: Label 'This test report cannot run in a production environment.', Comment = 'ESP="Este informe de pruebas no se puede ejecutar en un entorno de producción."';
        JMCConfirmationErr: Label 'Select Confirm Test Data Update before running this report.', Comment = 'ESP="Marque Confirmar actualización de datos de pruebas antes de ejecutar este informe."';
        JMCCompletedMsg: Label 'Test item LINEA update completed. Updated: %1. Preserved: %2. Run Calculate All Costs again.', Comment = 'ESP="Actualización de LINEA de productos de pruebas completada. Actualizados: %1. Conservados: %2. Ejecute Calcular todos los costes de nuevo."';
}
