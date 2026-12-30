page 53172 "JMC Dash Purch. Invoice Lines"
{
    Caption = 'Dashboard Purchase Invoice Lines', Comment = 'ESP="Dashboard líneas de factura de compra"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Purchase Invoice Line', Comment = 'ESP="Línea de factura de compra"';
    EntitySetCaption = 'Purchase Invoice Lines', Comment = 'ESP="Líneas de factura de compra"';
    EntityName = 'purchaseInvoiceLine';
    EntitySetName = 'purchaseInvoiceLines';

    PageType = API;
    SourceTable = "Purch. Inv. Line";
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
                field(invoiceNo; Rec."Document No.")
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
                field(vendorName; PurchInvHeader."Buy-from Vendor Name")
                {
                }
                field(vendorInvoiceNo; PurchInvHeader."Vendor Invoice No.")
                {
                }
                field(purchaserCode; PurchInvHeader."Purchaser Code")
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
                field(quantity; Rec.Quantity)
                {
                }
                field(currencyCode; PurchInvHeader."Currency Code")
                {
                }
                field(currencyFactor; PurchInvHeader."Currency Factor")
                {
                }
                field(amountExclVatLcy; AmountExclVatLcy)
                {
                }
                field(orderNo; Rec."Order No.")
                {
                }
                field(orderLineNo; Rec."Order Line No.")
                {
                }
                field(receiptNo; Rec."Receipt No.")
                {
                }
                field(receiptLineNo; Rec."Receipt Line No.")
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
        PurchInvHeader: Record "Purch. Inv. Header";
        BusinessLineMgt: Codeunit "JMC Dash Business Line";
        BusinessLineName: Text[50];
        AmountExclVatLcy: Decimal;

    trigger OnAfterGetRecord()
    begin
        BusinessLineName := BusinessLineMgt.GetName(Rec."Shortcut Dimension 1 Code");
        LoadHeader();
        AmountExclVatLcy := Rec.Amount;
        if PurchInvHeader."Currency Factor" <> 0 then
            AmountExclVatLcy := Round(Rec.Amount / PurchInvHeader."Currency Factor", 0.01);
    end;

    local procedure LoadHeader()
    begin
        if PurchInvHeader."No." = Rec."Document No." then
            exit;
        PurchInvHeader.SetLoadFields("Buy-from Vendor Name", "Vendor Invoice No.", "Purchaser Code", "Currency Code", "Currency Factor");
        if not PurchInvHeader.Get(Rec."Document No.") then
            Clear(PurchInvHeader);
    end;
}
