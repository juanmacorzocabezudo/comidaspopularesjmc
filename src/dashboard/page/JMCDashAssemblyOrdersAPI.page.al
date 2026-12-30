page 53176 "JMC Dash Assembly Orders"
{
    Caption = 'Dashboard Assembly Orders', Comment = 'ESP="Dashboard pedidos de ensamblado"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Assembly Order', Comment = 'ESP="Pedido de ensamblado"';
    EntitySetCaption = 'Assembly Orders', Comment = 'ESP="Pedidos de ensamblado"';
    EntityName = 'assemblyOrder';
    EntitySetName = 'assemblyOrders';

    PageType = API;
    SourceTable = "Assembly Header";
    SourceTableView = where("Document Type" = const(Order));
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
                field(orderNo; Rec."No.")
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
                field(status; Rec.Status)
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
                field(postingDate; Rec."Posting Date")
                {
                }
                field(unitOfMeasureCode; Rec."Unit of Measure Code")
                {
                }
                field(quantity; Rec.Quantity)
                {
                }
                field(assembledQuantity; Rec."Assembled Quantity")
                {
                }
                field(remainingQuantity; Rec."Remaining Quantity")
                {
                }
                field(unitCost; Rec."Unit Cost")
                {
                }
                field(costAmount; Rec."Cost Amount")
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
