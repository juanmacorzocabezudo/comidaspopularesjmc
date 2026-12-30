page 53166 "JMC Dash Sales Invoice Lines"
{
    Caption = 'Dashboard Sales Invoice Lines', Comment = 'ESP="Dashboard líneas de factura de venta"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Sales Invoice Line', Comment = 'ESP="Línea de factura de venta"';
    EntitySetCaption = 'Sales Invoice Lines', Comment = 'ESP="Líneas de factura de venta"';
    EntityName = 'salesInvoiceLine';
    EntitySetName = 'salesInvoiceLines';

    PageType = API;
    SourceTable = "Sales Invoice Line";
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
                field(customerNo; Rec."Sell-to Customer No.")
                {
                }
                field(customerName; SalesInvoiceHeader."Sell-to Customer Name")
                {
                }
                field(salespersonCode; SalesInvoiceHeader."Salesperson Code")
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
                field(currencyCode; SalesInvoiceHeader."Currency Code")
                {
                }
                field(currencyFactor; SalesInvoiceHeader."Currency Factor")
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
                field(shipmentNo; Rec."Shipment No.")
                {
                }
                field(shipmentLineNo; Rec."Shipment Line No.")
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
        SalesInvoiceHeader: Record "Sales Invoice Header";
        BusinessLineMgt: Codeunit "JMC Dash Business Line";
        BusinessLineName: Text[50];
        AmountExclVatLcy: Decimal;

    trigger OnAfterGetRecord()
    begin
        BusinessLineName := BusinessLineMgt.GetName(Rec."Shortcut Dimension 1 Code");
        LoadHeader();
        AmountExclVatLcy := Rec.Amount;
        if SalesInvoiceHeader."Currency Factor" <> 0 then
            AmountExclVatLcy := Round(Rec.Amount / SalesInvoiceHeader."Currency Factor", 0.01);
    end;

    local procedure LoadHeader()
    begin
        if SalesInvoiceHeader."No." = Rec."Document No." then
            exit;
        SalesInvoiceHeader.SetLoadFields("Sell-to Customer Name", "Salesperson Code", "Currency Code", "Currency Factor");
        if not SalesInvoiceHeader.Get(Rec."Document No.") then
            Clear(SalesInvoiceHeader);
    end;
}
