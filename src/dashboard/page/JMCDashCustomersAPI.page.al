page 53184 "JMC Dash Customers"
{
    Caption = 'Dashboard Customers', Comment = 'ESP="Dashboard clientes"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Customer', Comment = 'ESP="Cliente"';
    EntitySetCaption = 'Customers', Comment = 'ESP="Clientes"';
    EntityName = 'customer';
    EntitySetName = 'customers';

    PageType = API;
    SourceTable = Customer;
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
                field(customerNo; Rec."No.")
                {
                }
                field(name; Rec.Name)
                {
                }
                field(city; Rec.City)
                {
                }
                field(postCode; Rec."Post Code")
                {
                }
                field(county; Rec.County)
                {
                }
                field(countryRegionCode; Rec."Country/Region Code")
                {
                }
                field(salespersonCode; Rec."Salesperson Code")
                {
                }
                field(customerType; Rec."JMC Customer Type")
                {
                }
                field(paymentTermsCode; Rec."Payment Terms Code")
                {
                }
                field(paymentMethodCode; Rec."Payment Method Code")
                {
                }
                field(customerPostingGroup; Rec."Customer Posting Group")
                {
                }
                field(creditLimitLcy; Rec."Credit Limit (LCY)")
                {
                }
                field(blocked; Rec.Blocked)
                {
                }
                field(lastDateModified; Rec."Last Date Modified")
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

    trigger OnAfterGetRecord()
    begin
        BusinessLineName := BusinessLineMgt.GetName(Rec."Global Dimension 1 Code");
    end;
}
