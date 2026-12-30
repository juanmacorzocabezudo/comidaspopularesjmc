page 53187 "JMC Dash Purch. Quote Lines"
{
    Caption = 'Dashboard Purchase Quote Lines', Comment = 'ESP="Dashboard líneas de oferta de compra"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Purchase Quote Line', Comment = 'ESP="Línea de oferta de compra"';
    EntitySetCaption = 'Purchase Quote Lines', Comment = 'ESP="Líneas de oferta de compra"';
    EntityName = 'purchaseQuoteLine';
    EntitySetName = 'purchaseQuoteLines';

    PageType = API;
    SourceTable = "Purchase Line";
    SourceTableView = where("Document Type" = const(Quote), Type = filter(<> " "));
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
                field(quoteNo; Rec."Document No.")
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
                field(quoteStatus; PurchaseHeader.Status)
                {
                }
                field(documentDate; PurchaseHeader."Document Date")
                {
                }
                field(orderDate; Rec."Order Date")
                {
                }
                field(expectedReceiptDate; Rec."Expected Receipt Date")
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
                field(amountExclVatLcy; AmountExclVatLcy)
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
        AmountExclVatLcy: Decimal;

    trigger OnAfterGetRecord()
    begin
        BusinessLineName := BusinessLineMgt.GetName(Rec."Shortcut Dimension 1 Code");
        LoadHeader();
        AmountExclVatLcy := Rec.Amount;
        if PurchaseHeader."Currency Factor" <> 0 then
            AmountExclVatLcy := Round(Rec.Amount / PurchaseHeader."Currency Factor", 0.01);
    end;

    local procedure LoadHeader()
    begin
        if (PurchaseHeader."Document Type" = Rec."Document Type") and (PurchaseHeader."No." = Rec."Document No.") then
            exit;
        PurchaseHeader.SetLoadFields("Buy-from Vendor Name", Status, "Document Date", "Currency Factor");
        if not PurchaseHeader.Get(Rec."Document Type", Rec."Document No.") then
            Clear(PurchaseHeader);
    end;
}
