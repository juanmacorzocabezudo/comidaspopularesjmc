page 53174 "JMC Dash Purchase Entries"
{
    Caption = 'Dashboard Purchase Entries', Comment = 'ESP="Dashboard movimientos de compras"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Purchase Entry', Comment = 'ESP="Movimiento de compras"';
    EntitySetCaption = 'Purchase Entries', Comment = 'ESP="Movimientos de compras"';
    EntityName = 'purchaseEntry';
    EntitySetName = 'purchaseEntries';

    PageType = API;
    SourceTable = "Vendor Ledger Entry";
    SourceTableView = where("Document Type" = filter(Invoice | "Credit Memo"));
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
                field(entryNo; Rec."Entry No.")
                {
                }
                field(vendorNo; Rec."Vendor No.")
                {
                }
                field(vendorName; Rec."Vendor Name")
                {
                }
                field(purchaserCode; Rec."Purchaser Code")
                {
                }
                field(postingDate; Rec."Posting Date")
                {
                }
                field(documentDate; Rec."Document Date")
                {
                }
                field(dueDate; Rec."Due Date")
                {
                }
                field(documentType; Rec."Document Type")
                {
                }
                field(documentNo; Rec."Document No.")
                {
                }
                field(externalDocumentNo; Rec."External Document No.")
                {
                }
                field(description; Rec.Description)
                {
                }
                field(currencyCode; Rec."Currency Code")
                {
                }
                field(purchaseLcy; PurchaseLcy)
                {
                }
                field(remainingAmountInclVatLcy; RemainingAmountInclVatLcy)
                {
                }
                field(open; Rec.Open)
                {
                }
                field(reversed; Rec.Reversed)
                {
                }
                field(businessLineCode; Rec."Global Dimension 1 Code")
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
        PurchaseLcy: Decimal;
        RemainingAmountInclVatLcy: Decimal;

    trigger OnAfterGetRecord()
    begin
        BusinessLineName := BusinessLineMgt.GetName(Rec."Global Dimension 1 Code");
        Rec.CalcFields("Remaining Amt. (LCY)");
        // Vendor ledger amounts are negative for invoices; reversed so purchases are positive and credit memos negative
        PurchaseLcy := -Rec."Purchase (LCY)";
        RemainingAmountInclVatLcy := -Rec."Remaining Amt. (LCY)";
    end;
}
