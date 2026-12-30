page 53171 "JMC Dash Purch. Receipt Lines"
{
    Caption = 'Dashboard Purchase Receipt Lines', Comment = 'ESP="Dashboard líneas de albarán de compra"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Purchase Receipt Line', Comment = 'ESP="Línea de albarán de compra"';
    EntitySetCaption = 'Purchase Receipt Lines', Comment = 'ESP="Líneas de albarán de compra"';
    EntityName = 'purchaseReceiptLine';
    EntitySetName = 'purchaseReceiptLines';

    PageType = API;
    SourceTable = "Purch. Rcpt. Line";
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
                field(receiptNo; Rec."Document No.")
                {
                }
                field(lineNo; Rec."Line No.")
                {
                }
                field(postingDate; Rec."Posting Date")
                {
                }
                field(vendorNo; Rec."Buy-from Vendor No.")
                {
                }
                field(vendorName; PurchRcptHeader."Buy-from Vendor Name")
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
                field(qtyRcdNotInvoiced; Rec."Qty. Rcd. Not Invoiced")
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
                field(correction; Rec.Correction)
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
        PurchRcptHeader: Record "Purch. Rcpt. Header";
        BusinessLineMgt: Codeunit "JMC Dash Business Line";
        BusinessLineName: Text[50];

    trigger OnAfterGetRecord()
    begin
        BusinessLineName := BusinessLineMgt.GetName(Rec."Shortcut Dimension 1 Code");
        if PurchRcptHeader."No." = Rec."Document No." then
            exit;
        PurchRcptHeader.SetLoadFields("Buy-from Vendor Name");
        if not PurchRcptHeader.Get(Rec."Document No.") then
            Clear(PurchRcptHeader);
    end;
}
