report 53118 "JMC Clear PI Structure Costs"
{
    Caption = 'Clear PI Structure Costs', Comment = 'ESP="Poner a cero estructura PI"';
    UsageCategory = Tasks;
    ApplicationArea = All;
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        jmcStructureCosts: Codeunit "JMC Structure Recipe Costs";
        jmcChanged: Integer;
        jmcAlreadyZero: Integer;
        jmcMissingItems: Integer;
        jmcFirstMissingItem: Code[20];
        jmcConfirmQst: Label 'Set existing C01 values to zero in all current PI recipes, including blocked items? The C01 type is preserved. Other costs and archived versions will not change. Calculate all costs again afterwards.', Comment = 'ESP="¿Poner a cero los valores C01 existentes de todas las recetas actuales de PI, incluidos los productos bloqueados? Se conservará el tipo de C01. No se modificarán otros costes ni versiones archivadas. Después debe calcular todos los costes de nuevo."';
        jmcCompletedMsg: Label 'PI structure costs cleared. Recipes changed: %1. Already zero: %2. Calculate all costs again before applying costs.', Comment = 'ESP="Costes de estructura PI puestos a cero. Recetas modificadas: %1. Ya estaban a cero: %2. Calcule todos los costes de nuevo antes de aplicar costes."';
        jmcMissingItemsMsg: Label '%1 C01 records were not changed because their item does not exist or is not accessible. First item: %2. Review the corresponding additional cost records.', Comment = 'ESP="No se han modificado %1 registros C01 porque su producto no existe o no es accesible. Primer producto: %2. Revise los registros de costes adicionales correspondientes."';
    begin
        if not Confirm(jmcConfirmQst, false) then
            exit;
        jmcStructureCosts.ClearIntermediateStructureCosts(jmcChanged, jmcAlreadyZero, jmcMissingItems, jmcFirstMissingItem);
        Message(jmcCompletedMsg, jmcChanged, jmcAlreadyZero);
        if jmcMissingItems > 0 then
            Message(jmcMissingItemsMsg, jmcMissingItems, jmcFirstMissingItem);
    end;
}
