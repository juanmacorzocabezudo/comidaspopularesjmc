page 53193 "JMC Dash Supplies"
{
    Caption = 'Dashboard Supplies', Comment = 'ESP="Dashboard suministros"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Supply', Comment = 'ESP="Suministro"';
    EntitySetCaption = 'Supplies', Comment = 'ESP="Suministros"';
    EntityName = 'supply';
    EntitySetName = 'supplies';

    PageType = API;
    SourceTable = Supply;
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
                field(supplyType; Rec.Type)
                {
                }
                field(supplyNo; Rec."No.")
                {
                }
                field(description; Rec.Description)
                {
                }
                field(unitOfMeasure; Rec."Unit of measurement")
                {
                }
                field(quantity; Rec.Quantity)
                {
                }
                field(price; Rec.Price)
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
