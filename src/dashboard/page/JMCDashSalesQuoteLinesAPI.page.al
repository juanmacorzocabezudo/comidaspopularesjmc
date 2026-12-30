page 53185 "JMC Dash Sales Quote Lines"
{
    Caption = 'Dashboard Sales Quote Lines', Comment = 'ESP="Dashboard líneas de presupuesto de venta"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Sales Quote Line', Comment = 'ESP="Línea de presupuesto de venta"';
    EntitySetCaption = 'Sales Quote Lines', Comment = 'ESP="Líneas de presupuesto de venta"';
    EntityName = 'salesQuoteLine';
    EntitySetName = 'salesQuoteLines';

    PageType = API;
    SourceTable = "Sales Line";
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
                field(customerNo; Rec."Sell-to Customer No.")
                {
                }
                field(customerName; SalesHeader."Sell-to Customer Name")
                {
                }
                field(quoteStatus; SalesHeader.Status)
                {
                }
                field(documentDate; SalesHeader."Document Date")
                {
                }
                field(quoteValidUntilDate; SalesHeader."Quote Valid Until Date")
                {
                }
                field(quoteAccepted; SalesHeader."Quote Accepted")
                {
                }
                field(quoteAcceptedDate; SalesHeader."Quote Accepted Date")
                {
                }
                field(shipmentDate; Rec."Shipment Date")
                {
                }
                field(requestedDeliveryDate; Rec."Requested Delivery Date")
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
                field(eventNo; Rec.NoEvento)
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
        AmountExclVatLcy: Decimal;

    trigger OnAfterGetRecord()
    begin
        BusinessLineName := BusinessLineMgt.GetName(Rec."Shortcut Dimension 1 Code");
        LoadHeader();
        AmountExclVatLcy := Rec.Amount;
        if SalesHeader."Currency Factor" <> 0 then
            AmountExclVatLcy := Round(Rec.Amount / SalesHeader."Currency Factor", 0.01);
    end;

    local procedure LoadHeader()
    begin
        if (SalesHeader."Document Type" = Rec."Document Type") and (SalesHeader."No." = Rec."Document No.") then
            exit;
        SalesHeader.SetLoadFields("Sell-to Customer Name", Status, "Document Date", "Quote Valid Until Date", "Quote Accepted", "Quote Accepted Date", "Currency Factor");
        if not SalesHeader.Get(Rec."Document Type", Rec."Document No.") then
            Clear(SalesHeader);
    end;
}
