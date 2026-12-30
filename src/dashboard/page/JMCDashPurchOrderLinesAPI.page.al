page 53170 "JMC Dash Purch. Order Lines"
{
    Caption = 'Dashboard Purchase Order Lines', Comment = 'ESP="Dashboard líneas de pedido de compra"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Purchase Order Line', Comment = 'ESP="Línea de pedido de compra"';
    EntitySetCaption = 'Purchase Order Lines', Comment = 'ESP="Líneas de pedido de compra"';
    EntityName = 'purchaseOrderLine';
    EntitySetName = 'purchaseOrderLines';

    PageType = API;
    SourceTable = "Purchase Line";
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
                field(vendorNo; Rec."Buy-from Vendor No.")
                {
                }
                field(vendorName; PurchaseHeader."Buy-from Vendor Name")
                {
                }
                field(orderStatus; PurchaseHeader.Status)
                {
                }
                field(vendorOrderNo; PurchaseHeader."Vendor Order No.")
                {
                }
                field(orderDate; Rec."Order Date")
                {
                }
                field(expectedReceiptDate; Rec."Expected Receipt Date")
                {
                }
                field(requestedReceiptDate; Rec."Requested Receipt Date")
                {
                }
                field(promisedReceiptDate; Rec."Promised Receipt Date")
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
                field(quantityReceived; Rec."Quantity Received")
                {
                }
                field(quantityInvoiced; Rec."Quantity Invoiced")
                {
                }
                field(outstandingQuantity; Rec."Outstanding Quantity")
                {
                }
                field(qtyRcdNotInvoiced; Rec."Qty. Rcd. Not Invoiced")
                {
                }
                field(outstandingAmountExclVatLcy; Rec."Outstanding Amt. Ex. VAT (LCY)")
                {
                }
                field(receivedNotInvoicedAmountExclVatLcy; Rec."A. Rcd. Not Inv. Ex. VAT (LCY)")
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
        PurchaseHeader: Record "Purchase Header";
        BusinessLineMgt: Codeunit "JMC Dash Business Line";
        BusinessLineName: Text[50];

    trigger OnAfterGetRecord()
    begin
        BusinessLineName := BusinessLineMgt.GetName(Rec."Shortcut Dimension 1 Code");
        if (PurchaseHeader."Document Type" = Rec."Document Type") and (PurchaseHeader."No." = Rec."Document No.") then
            exit;
        PurchaseHeader.SetLoadFields("Buy-from Vendor Name", Status, "Vendor Order No.");
        if not PurchaseHeader.Get(Rec."Document Type", Rec."Document No.") then
            Clear(PurchaseHeader);
    end;
}
