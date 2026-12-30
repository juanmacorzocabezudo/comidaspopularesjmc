page 53183 "JMC Dash Items"
{
    Caption = 'Dashboard Items', Comment = 'ESP="Dashboard productos"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Item', Comment = 'ESP="Producto"';
    EntitySetCaption = 'Items', Comment = 'ESP="Productos"';
    EntityName = 'item';
    EntitySetName = 'items';

    PageType = API;
    SourceTable = Item;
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
                field(itemNo; Rec."No.")
                {
                }
                field(description; Rec.Description)
                {
                }
                field(itemType; Rec.Type)
                {
                }
                field(itemCategoryCode; Rec."Item Category Code")
                {
                }
                field(subItemCategoryCode; Rec."JMC Sub Item Category Code")
                {
                }
                field(categoryType; Rec."JMC Category Type")
                {
                }
                field(baseUnitOfMeasure; Rec."Base Unit of Measure")
                {
                }
                field(unitPrice; Rec."Unit Price")
                {
                }
                field(unitCost; Rec."Unit Cost")
                {
                }
                field(standardCost; Rec."Standard Cost")
                {
                }
                field(lastDirectCost; Rec."Last Direct Cost")
                {
                }
                field(costingMethod; Rec."Costing Method")
                {
                }
                field(vendorNo; Rec."Vendor No.")
                {
                }
                field(replenishmentSystem; Rec."Replenishment System")
                {
                }
                field(safetyStockQuantity; Rec."Safety Stock Quantity")
                {
                }
                field(reorderPoint; Rec."Reorder Point")
                {
                }
                field(netWeight; Rec."Net Weight")
                {
                }
                field(blocked; Rec.Blocked)
                {
                }
                field(critical; Rec.Critico)
                {
                }
                field(recipeLot; Rec."Lote Receta")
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
