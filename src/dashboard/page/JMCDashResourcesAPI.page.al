page 53198 "JMC Dash Resources"
{
    Caption = 'Dashboard Resources', Comment = 'ESP="Dashboard recursos"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Resource', Comment = 'ESP="Recurso"';
    EntitySetCaption = 'Resources', Comment = 'ESP="Recursos"';
    EntityName = 'resource';
    EntitySetName = 'resources';

    PageType = API;
    SourceTable = Resource;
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
                field(resourceNo; Rec."No.")
                {
                }
                field(name; Rec.Name)
                {
                }
                field(resourceType; Rec.Type)
                {
                }
                field(resourceGroupNo; Rec."Resource Group No.")
                {
                }
                field(baseUnitOfMeasure; Rec."Base Unit of Measure")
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
                field(unitPrice; Rec."Unit Price")
                {
                }
                field(vendorNo; Rec."Vendor No.")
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
