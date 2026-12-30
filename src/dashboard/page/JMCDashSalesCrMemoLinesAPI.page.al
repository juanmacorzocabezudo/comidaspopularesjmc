page 53167 "JMC Dash Sales Cr. Memo Lines"
{
    Caption = 'Dashboard Sales Credit Memo Lines', Comment = 'ESP="Dashboard líneas de abono de venta"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Sales Credit Memo Line', Comment = 'ESP="Línea de abono de venta"';
    EntitySetCaption = 'Sales Credit Memo Lines', Comment = 'ESP="Líneas de abono de venta"';
    EntityName = 'salesCreditMemoLine';
    EntitySetName = 'salesCreditMemoLines';

    PageType = API;
    SourceTable = "Sales Cr.Memo Line";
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
                field(customerNo; Rec."Sell-to Customer No.")
                {
                }
                field(customerName; SalesCrMemoHeader."Sell-to Customer Name")
                {
                }
                field(salespersonCode; SalesCrMemoHeader."Salesperson Code")
                {
                }
                field(appliesToDocNo; SalesCrMemoHeader."Applies-to Doc. No.")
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
                field(currencyCode; SalesCrMemoHeader."Currency Code")
                {
                }
                field(currencyFactor; SalesCrMemoHeader."Currency Factor")
                {
                }
                field(amountExclVatLcy; AmountExclVatLcy)
                {
                }
                field(eventNo; SalesCrMemoHeader.NoEvento)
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
        SalesCrMemoHeader: Record "Sales Cr.Memo Header";
        BusinessLineMgt: Codeunit "JMC Dash Business Line";
        BusinessLineName: Text[50];
        AmountExclVatLcy: Decimal;
        SignedQuantity: Decimal;

    trigger OnAfterGetRecord()
    begin
        BusinessLineName := BusinessLineMgt.GetName(Rec."Shortcut Dimension 1 Code");
        LoadHeader();
        AmountExclVatLcy := Rec.Amount;
        if SalesCrMemoHeader."Currency Factor" <> 0 then
            AmountExclVatLcy := Round(Rec.Amount / SalesCrMemoHeader."Currency Factor", 0.01);
        AmountExclVatLcy := -AmountExclVatLcy;
        SignedQuantity := -Rec.Quantity;
    end;

    local procedure LoadHeader()
    begin
        if SalesCrMemoHeader."No." = Rec."Document No." then
            exit;
        SalesCrMemoHeader.SetLoadFields("Sell-to Customer Name", "Salesperson Code", "Applies-to Doc. No.", "Currency Code", "Currency Factor", NoEvento);
        if not SalesCrMemoHeader.Get(Rec."Document No.") then
            Clear(SalesCrMemoHeader);
    end;
}
