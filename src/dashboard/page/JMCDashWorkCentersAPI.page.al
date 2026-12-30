page 53195 "JMC Dash Work Centers"
{
    Caption = 'Dashboard Work Centers', Comment = 'ESP="Dashboard centros de trabajo"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Work Center', Comment = 'ESP="Centro de trabajo"';
    EntitySetCaption = 'Work Centers', Comment = 'ESP="Centros de trabajo"';
    EntityName = 'workCenter';
    EntitySetName = 'workCenters';

    PageType = API;
    SourceTable = "Work center Header";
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
                field(workCenterNo; Rec."No.")
                {
                }
                field(description; Rec.Description)
                {
                }
                field(unitOfMeasure; Rec."Unit of Mesaruement")
                {
                }
                field(totalCost; Rec."Total Cost")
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
