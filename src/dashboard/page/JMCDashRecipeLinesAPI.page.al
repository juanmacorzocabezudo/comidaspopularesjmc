page 53191 "JMC Dash Recipe Lines"
{
    Caption = 'Dashboard Recipe Lines', Comment = 'ESP="Dashboard líneas de receta"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Recipe Line', Comment = 'ESP="Línea de receta"';
    EntitySetCaption = 'Recipe Lines', Comment = 'ESP="Líneas de receta"';
    EntityName = 'recipeLine';
    EntitySetName = 'recipeLines';

    PageType = API;
    SourceTable = "BOM Component";
    DataAccessIntent = ReadOnly;
    DelayedInsert = true;
    ODataKeyFields = SystemId;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id', Comment = 'ESP="Id"';
                }
                field(recipeNo; Rec."Parent Item No.")
                {
                }
                field(recipeDescription; ParentItem.Description)
                {
                }
                field(lineNo; Rec."Line No.")
                {
                }
                field(lineType; Rec.Type)
                {
                }
                field(componentNo; Rec."No.")
                {
                }
                field(description; Rec.Description)
                {
                }
                field(variantCode; Rec."Variant Code")
                {
                }
                field(unitOfMeasureCode; Rec."Unit of Measure Code")
                {
                }
                field(quantityPer; Rec."Quantity per")
                {
                }
                field(quantityPerLot; Rec."Cantidad por Lote")
                {
                }
                field(percLoss; Rec."Perc. Loss")
                {
                }
                field(netAmount; Rec."Net Amount")
                {
                }
                field(unitCost; Rec.CosteUnitario)
                {
                }
                field(calculatedCost; Rec."Coste Calculado")
                {
                }
                field(costImportance; Rec."Importancia en Coste")
                {
                }
                field(assemblyBom; Rec."Assembly BOM")
                {
                }
                field(position; Rec.Position)
                {
                }
                field(resourceUsageType; Rec."Resource Usage Type")
                {
                }
                field(resourceType; Rec.TipoRecurso)
                {
                }
                field(subcontracted; Rec.Maquila)
                {
                }
                field(workCenterCode; Rec.CentroTrabajo)
                {
                }
                field(comment; Rec.Comentario)
                {
                }
                field(businessLineCode; ParentItem."Global Dimension 1 Code")
                {
                }
                field(businessLineName; BusinessLineName)
                {
                }
                field(lastModifiedDateTime; Rec.SystemModifiedAt)
                {
                    Caption = 'Last Modified Date Time', Comment = 'ESP="Fecha/hora última modificación"';
                }
            }
        }
    }

    var
        ParentItem: Record Item;
        BusinessLineMgt: Codeunit "JMC Dash Business Line";
        BusinessLineName: Text[50];

    trigger OnAfterGetRecord()
    begin
        if ParentItem."No." <> Rec."Parent Item No." then begin
            ParentItem.SetLoadFields(Description, "Global Dimension 1 Code");
            if not ParentItem.Get(Rec."Parent Item No.") then
                Clear(ParentItem);
        end;
        BusinessLineName := BusinessLineMgt.GetName(ParentItem."Global Dimension 1 Code");
    end;
}
