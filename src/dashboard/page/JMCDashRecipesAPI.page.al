page 53190 "JMC Dash Recipes"
{
    Caption = 'Dashboard Recipes', Comment = 'ESP="Dashboard recetas"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Recipe', Comment = 'ESP="Receta"';
    EntitySetCaption = 'Recipes', Comment = 'ESP="Recetas"';
    EntityName = 'recipe';
    EntitySetName = 'recipes';

    PageType = API;
    SourceTable = Item;
    SourceTableView = where("Assembly BOM" = const(true));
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
                field(recipeNo; Rec."No.")
                {
                }
                field(description; Rec.Description)
                {
                }
                field(itemCategoryCode; Rec."Item Category Code")
                {
                }
                field(baseUnitOfMeasure; Rec."Base Unit of Measure")
                {
                }
                field(recipeLot; Rec."Lote Receta")
                {
                }
                field(unitLot; Rec."Lote Unitario")
                {
                }
                field(statisticsLot; Rec."Statistics Lot")
                {
                }
                field(statisticsUnitOfMeasure; Rec."Statistics Unit of Measurement")
                {
                }
                field(bomStatus; Rec."Status LM")
                {
                }
                field(format; Rec.Formato)
                {
                }
                field(percLoss; Rec."Perc. Loss")
                {
                }
                field(standardCost; Rec."Standard Cost")
                {
                }
                field(unitCost; Rec."Unit Cost")
                {
                }
                field(fixedBomCost; Rec.Receta_CosteLMFijado)
                {
                }
                field(lastDirectCost; Rec."Last Direct Cost")
                {
                }
                field(unitPrice; Rec."Unit Price")
                {
                }
                field(bitesPerTray; Rec."Bocados por bandeja")
                {
                }
                field(bitesPerDiner; Rec."Bocados por comensal")
                {
                }
                field(blocked; Rec.Blocked)
                {
                }
                field(lastDateModified; Rec."Last Date Modified")
                {
                }
                field(businessLineCode; Rec."Global Dimension 1 Code")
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
        BusinessLineMgt: Codeunit "JMC Dash Business Line";
        BusinessLineName: Text[50];

    trigger OnAfterGetRecord()
    begin
        BusinessLineName := BusinessLineMgt.GetName(Rec."Global Dimension 1 Code");
    end;
}
