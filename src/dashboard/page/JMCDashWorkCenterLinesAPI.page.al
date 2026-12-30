page 53196 "JMC Dash Work Center Lines"
{
    Caption = 'Dashboard Work Center Lines', Comment = 'ESP="Dashboard líneas de centro de trabajo"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Work Center Line', Comment = 'ESP="Línea de centro de trabajo"';
    EntitySetCaption = 'Work Center Lines', Comment = 'ESP="Líneas de centro de trabajo"';
    EntityName = 'workCenterLine';
    EntitySetName = 'workCenterLines';

    PageType = API;
    SourceTable = "Work Center Line";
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
                field(workCenterNo; Rec."Work Center No.")
                {
                }
                field(lineNo; Rec.Line)
                {
                }
                field(lineType; Rec.Type)
                {
                }
                field(resourceNo; Rec."No.")
                {
                }
                field(resourceName; Rec."Resource Name")
                {
                }
                field(quantityPer; Rec."Quantity per")
                {
                }
                field(unitOfMeasure; Rec."Unit of Mesaruement")
                {
                }
                field(resourceCost; Rec."Resource Cost")
                {
                }
                field(cost; Rec.Cost)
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
