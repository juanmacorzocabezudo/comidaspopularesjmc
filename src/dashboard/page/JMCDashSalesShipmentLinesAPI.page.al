page 53165 "JMC Dash Sales Shipment Lines"
{
    Caption = 'Dashboard Sales Shipment Lines', Comment = 'ESP="Dashboard líneas de albarán de venta"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Sales Shipment Line', Comment = 'ESP="Línea de albarán de venta"';
    EntitySetCaption = 'Sales Shipment Lines', Comment = 'ESP="Líneas de albarán de venta"';
    EntityName = 'salesShipmentLine';
    EntitySetName = 'salesShipmentLines';

    PageType = API;
    SourceTable = "Sales Shipment Line";
    SourceTableView = where(Type = filter(<> " "));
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
                field(shipmentNo; Rec."Document No.")
                {
                }
                field(lineNo; Rec."Line No.")
                {
                }
                field(postingDate; Rec."Posting Date")
                {
                }
                field(customerNo; Rec."Sell-to Customer No.")
                {
                }
                field(customerName; SalesShipmentHeader."Sell-to Customer Name")
                {
                }
                field(orderNo; Rec."Order No.")
                {
                }
                field(orderLineNo; Rec."Order Line No.")
                {
                }
                field(lineType; Rec.Type)
                {
                }
                field(itemNo; Rec."No.")
                {
                }
                field(description; Rec.Description)
                {
                }
                field(unitOfMeasureCode; Rec."Unit of Measure Code")
                {
                }
                field(locationCode; Rec."Location Code")
                {
                }
                field(quantity; Rec.Quantity)
                {
                }
                field(quantityInvoiced; Rec."Quantity Invoiced")
                {
                }
                field(qtyShippedNotInvoiced; Rec."Qty. Shipped Not Invoiced")
                {
                }
                field(shipmentDate; Rec."Shipment Date")
                {
                }
                field(requestedDeliveryDate; Rec."Requested Delivery Date")
                {
                }
                field(promisedDeliveryDate; Rec."Promised Delivery Date")
                {
                }
                field(correction; Rec.Correction)
                {
                }
                field(eventNo; Rec.NoEvento)
                {
                }
                field(eventLineNo; Rec.LineaEvento)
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
        SalesShipmentHeader: Record "Sales Shipment Header";
        BusinessLineMgt: Codeunit "JMC Dash Business Line";
        BusinessLineName: Text[50];

    trigger OnAfterGetRecord()
    begin
        BusinessLineName := BusinessLineMgt.GetName(Rec."Shortcut Dimension 1 Code");
        if SalesShipmentHeader."No." = Rec."Document No." then
            exit;
        SalesShipmentHeader.SetLoadFields("Sell-to Customer Name");
        if not SalesShipmentHeader.Get(Rec."Document No.") then
            Clear(SalesShipmentHeader);
    end;
}
