page 53197 "JMC Dash Std Work Centers"
{
    Caption = 'Dashboard Standard Work Centers', Comment = 'ESP="Dashboard centros de trabajo estándar"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Standard Work Center', Comment = 'ESP="Centro de trabajo estándar"';
    EntitySetCaption = 'Standard Work Centers', Comment = 'ESP="Centros de trabajo estándar"';
    EntityName = 'standardWorkCenter';
    EntitySetName = 'standardWorkCenters';

    PageType = API;
    SourceTable = "Work Center";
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
                field(name; Rec.Name)
                {
                }
                field(workCenterGroupCode; Rec."Work Center Group Code")
                {
                }
                field(unitOfMeasureCode; Rec."Unit of Measure Code")
                {
                }
                field(capacity; Rec.Capacity)
                {
                }
                field(efficiency; Rec.Efficiency)
                {
                }
                field(directUnitCost; Rec."Direct Unit Cost")
                {
                }
                field(indirectCostPct; Rec."Indirect Cost %")
                {
                }
                field(unitCost; Rec."Unit Cost")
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
