page 53173 "JMC Dash Purch. Cr. Memo Lines"
{
    Caption = 'Dashboard Purchase Credit Memo Lines', Comment = 'ESP="Dashboard líneas de abono de compra"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Purchase Credit Memo Line', Comment = 'ESP="Línea de abono de compra"';
    EntitySetCaption = 'Purchase Credit Memo Lines', Comment = 'ESP="Líneas de abono de compra"';
    EntityName = 'purchaseCreditMemoLine';
    EntitySetName = 'purchaseCreditMemoLines';

    PageType = API;
    SourceTable = "Purch. Cr. Memo Line";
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
                field(creditMemoNo; Rec."Document No.")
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
                field(vendorName; PurchCrMemoHdr."Buy-from Vendor Name")
                {
                }
                field(vendorCreditMemoNo; PurchCrMemoHdr."Vendor Cr. Memo No.")
                {
                }
                field(purchaserCode; PurchCrMemoHdr."Purchaser Code")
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
                field(quantity; SignedQuantity)
                {
                }
                field(currencyCode; PurchCrMemoHdr."Currency Code")
                {
                }
                field(currencyFactor; PurchCrMemoHdr."Currency Factor")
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
        PurchCrMemoHdr: Record "Purch. Cr. Memo Hdr.";
        BusinessLineMgt: Codeunit "JMC Dash Business Line";
        BusinessLineName: Text[50];
        AmountExclVatLcy: Decimal;
        SignedQuantity: Decimal;

    trigger OnAfterGetRecord()
    begin
        BusinessLineName := BusinessLineMgt.GetName(Rec."Shortcut Dimension 1 Code");
        LoadHeader();
        AmountExclVatLcy := Rec.Amount;
        if PurchCrMemoHdr."Currency Factor" <> 0 then
            AmountExclVatLcy := Round(Rec.Amount / PurchCrMemoHdr."Currency Factor", 0.01);
        AmountExclVatLcy := -AmountExclVatLcy;
        SignedQuantity := -Rec.Quantity;
    end;

    local procedure LoadHeader()
    begin
        if PurchCrMemoHdr."No." = Rec."Document No." then
            exit;
        PurchCrMemoHdr.SetLoadFields("Buy-from Vendor Name", "Vendor Cr. Memo No.", "Purchaser Code", "Currency Code", "Currency Factor");
        if not PurchCrMemoHdr.Get(Rec."Document No.") then
            Clear(PurchCrMemoHdr);
    end;
}
