page 53177 "JMC Dash Assembly Order Lines"
{
    Caption = 'Dashboard Assembly Order Lines', Comment = 'ESP="Dashboard líneas de pedido de ensamblado"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Assembly Order Line', Comment = 'ESP="Línea de pedido de ensamblado"';
    EntitySetCaption = 'Assembly Order Lines', Comment = 'ESP="Líneas de pedido de ensamblado"';
    EntityName = 'assemblyOrderLine';
    EntitySetName = 'assemblyOrderLines';

    PageType = API;
    SourceTable = "Assembly Line";
    SourceTableView = where("Document Type" = const(Order), Type = filter(<> " "));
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
                field(orderNo; Rec."Document No.")
                {
                }
                field(lineNo; Rec."Line No.")
                {
                }
                field(parentItemNo; AssemblyHeader."Item No.")
                {
                }
                field(parentDescription; AssemblyHeader.Description)
                {
                }
                field(eventNo; AssemblyHeader.NoEvento)
                {
                }
                field(lineType; Rec.Type)
                {
                }
                field(componentNo; Rec."No.")
                {
                }
                field(description; Rec.Description)
                {
                }
                field(locationCode; Rec."Location Code")
                {
                }
                field(unitOfMeasureCode; Rec."Unit of Measure Code")
                {
                }
                field(dueDate; Rec."Due Date")
                {
                }
                field(quantityPer; Rec."Quantity per")
                {
                }
                field(quantity; Rec.Quantity)
                {
                }
                field(consumedQuantity; Rec."Consumed Quantity")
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
        AssemblyHeader: Record "Assembly Header";
        BusinessLineMgt: Codeunit "JMC Dash Business Line";
        BusinessLineName: Text[50];

    trigger OnAfterGetRecord()
    begin
        BusinessLineName := BusinessLineMgt.GetName(Rec."Shortcut Dimension 1 Code");
        if (AssemblyHeader."Document Type" = Rec."Document Type") and (AssemblyHeader."No." = Rec."Document No.") then
            exit;
        AssemblyHeader.SetLoadFields("Item No.", Description, NoEvento);
        if not AssemblyHeader.Get(Rec."Document Type", Rec."Document No.") then
            Clear(AssemblyHeader);
    end;
}
