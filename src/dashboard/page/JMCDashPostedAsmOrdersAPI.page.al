page 53178 "JMC Dash Posted Asm. Orders"
{
    Caption = 'Dashboard Posted Assembly Orders', Comment = 'ESP="Dashboard pedidos de ensamblado registrados"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Posted Assembly Order', Comment = 'ESP="Pedido de ensamblado registrado"';
    EntitySetCaption = 'Posted Assembly Orders', Comment = 'ESP="Pedidos de ensamblado registrados"';
    EntityName = 'postedAssemblyOrder';
    EntitySetName = 'postedAssemblyOrders';

    PageType = API;
    SourceTable = "Posted Assembly Header";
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
                field(postedOrderNo; Rec."No.")
                {
                }
                field(orderNo; Rec."Order No.")
                {
                }
                field(itemNo; Rec."Item No.")
                {
                }
                field(description; Rec.Description)
                {
                }
                field(locationCode; Rec."Location Code")
                {
                }
                field(postingDate; Rec."Posting Date")
                {
                }
                field(startingDate; Rec."Starting Date")
                {
                }
                field(endingDate; Rec."Ending Date")
                {
                }
                field(dueDate; Rec."Due Date")
                {
                }
                field(unitOfMeasureCode; Rec."Unit of Measure Code")
                {
                }
                field(quantity; Rec.Quantity)
                {
                }
                field(unitCost; Rec."Unit Cost")
                {
                }
                field(costAmount; Rec."Cost Amount")
                {
                }
                field(reversed; Rec.Reversed)
                {
                }
                field(eventNo; Rec.NoEvento)
                {
                }
                field(associatedOrder; Rec."Associated Order")
                {
                }
                field(associatedOrderNo; Rec."Associated Order No.")
                {
                }
                field(associatedOrderLineNo; Rec."Associated Order Line")
                {
                }
                field(businessLineCode; Rec."Shortcut Dimension 1 Code")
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
        BusinessLineName := BusinessLineMgt.GetName(Rec."Shortcut Dimension 1 Code");
    end;
}
