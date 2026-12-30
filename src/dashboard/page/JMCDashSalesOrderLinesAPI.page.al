page 53164 "JMC Dash Sales Order Lines"
{
    Caption = 'Dashboard Sales Order Lines', Comment = 'ESP="Dashboard líneas de pedido de venta"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Sales Order Line', Comment = 'ESP="Línea de pedido de venta"';
    EntitySetCaption = 'Sales Order Lines', Comment = 'ESP="Líneas de pedido de venta"';
    EntityName = 'salesOrderLine';
    EntitySetName = 'salesOrderLines';

    PageType = API;
    SourceTable = "Sales Line";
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
                field(customerNo; Rec."Sell-to Customer No.")
                {
                }
                field(customerName; SalesHeader."Sell-to Customer Name")
                {
                }
                field(orderStatus; SalesHeader.Status)
                {
                }
                field(externalDocumentNo; SalesHeader."External Document No.")
                {
                }
                field(orderDate; SalesHeader."Order Date")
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
                field(currencyCode; Rec."Currency Code")
                {
                }
                field(quantity; Rec.Quantity)
                {
                }
                field(quantityShipped; Rec."Quantity Shipped")
                {
                }
                field(quantityInvoiced; Rec."Quantity Invoiced")
                {
                }
                field(outstandingQuantity; Rec."Outstanding Quantity")
                {
                }
                field(qtyShippedNotInvoiced; Rec."Qty. Shipped Not Invoiced")
                {
                }
                field(outstandingAmountExclVatLcy; OutstandingAmountExclVatLcy)
                {
                }
                field(shippedNotInvoicedAmountExclVatLcy; Rec."Shipped Not Inv. (LCY) No VAT")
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
        SalesHeader: Record "Sales Header";
        BusinessLineMgt: Codeunit "JMC Dash Business Line";
        BusinessLineName: Text[50];
        OutstandingAmountExclVatLcy: Decimal;

    trigger OnAfterGetRecord()
    begin
        BusinessLineName := BusinessLineMgt.GetName(Rec."Shortcut Dimension 1 Code");
        LoadHeader();
        if Rec."VAT Calculation Type" = Rec."VAT Calculation Type"::"Full VAT" then
            OutstandingAmountExclVatLcy := 0
        else
            OutstandingAmountExclVatLcy := Round(Rec."Outstanding Amount (LCY)" / (1 + Rec."VAT %" / 100), 0.01);
    end;

    local procedure LoadHeader()
    begin
        if (SalesHeader."Document Type" = Rec."Document Type") and (SalesHeader."No." = Rec."Document No.") then
            exit;
        SalesHeader.SetLoadFields("Sell-to Customer Name", Status, "External Document No.", "Order Date");
        if not SalesHeader.Get(Rec."Document Type", Rec."Document No.") then
            Clear(SalesHeader);
    end;
}
