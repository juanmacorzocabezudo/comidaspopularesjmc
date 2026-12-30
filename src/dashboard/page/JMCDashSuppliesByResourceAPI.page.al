page 53194 "JMC Dash Supplies By Resource"
{
    Caption = 'Dashboard Supplies By Resource', Comment = 'ESP="Dashboard suministros por recurso"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Supply By Resource', Comment = 'ESP="Suministro por recurso"';
    EntitySetCaption = 'Supplies By Resource', Comment = 'ESP="Suministros por recurso"';
    EntityName = 'supplyByResource';
    EntitySetName = 'suppliesByResource';

    PageType = API;
    SourceTable = "Supply By Resource";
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
                field(resourceNo; Rec.Resource)
                {
                }
                field(resourceName; Rec."Resource Name")
                {
                }
                field(supplyType; Rec.Type)
                {
                }
                field(supplyNo; Rec."No.")
                {
                }
                field(description; Rec.Description)
                {
                }
                field(machine; Rec.Machine)
                {
                }
                field(supplyUnitOfMeasure; Rec."UofM Supply")
                {
                }
                field(resourceUnitOfMeasure; Rec."UofM Resource")
                {
                }
                field(quantityPer; Rec."Quantity per")
                {
                }
                field(price; Rec.Price)
                {
                }
                field(cost; Rec.Cost)
                {
                }
                field(resourceDirectCost; Rec."Resource Direct Cost")
                {
                }
                field(comment; Rec.Comment)
                {
                }
                field(lastModifiedDateTime; Rec.SystemModifiedAt)
                {
                    Caption = 'Last Modified Date Time', Comment = 'ESP="Fecha/hora última modificación"';
                }
            }
        }
    }
}
