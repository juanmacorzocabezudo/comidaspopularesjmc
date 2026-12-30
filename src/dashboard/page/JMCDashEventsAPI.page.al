page 53179 "JMC Dash Events"
{
    Caption = 'Dashboard Events', Comment = 'ESP="Dashboard eventos"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Event', Comment = 'ESP="Evento"';
    EntitySetCaption = 'Events', Comment = 'ESP="Eventos"';
    EntityName = 'event';
    EntitySetName = 'events';

    PageType = API;
    SourceTable = Evento;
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
                field(eventNo; Rec."Codigo Evento")
                {
                }
                field(description; Rec.Descripcion)
                {
                }
                field(eventType; Rec."Tipo Evento")
                {
                }
                field(status; Rec.Estado)
                {
                }
                field(customerNo; Rec."Codigo Cliente")
                {
                }
                field(customerName; Customer.Name)
                {
                }
                field(customerType; Rec."JMC Customer Type")
                {
                }
                field(salespersonCode; Rec.CodVendedor)
                {
                }
                field(creationDate; Rec.FechaAlta)
                {
                }
                field(eventDate; Rec."Fecha Evento")
                {
                }
                field(eventTime; Rec."Hora Evento")
                {
                }
                field(timeSlot; Rec."Franja horaria")
                {
                }
                field(totalAdults; Rec."Total Adultos")
                {
                }
                field(totalChildren; Rec."Total Ninos")
                {
                }
                field(attendees; Attendees)
                {
                }
                field(contracted; Rec.Contratado)
                {
                }
                field(amountExclVatLcy; Rec."Importe Total Evento")
                {
                }
                field(amountInclVatLcy; Rec."Importe Total IVA Incluido")
                {
                }
                field(rejectedAmountExclVatLcy; Rec."Importe Rechazado")
                {
                }
                field(contractedAmountExclVatLcy; ContractedAmount)
                {
                }
                field(depositPaid; Rec.Senalizado)
                {
                }
                field(depositAmount; Rec."Imp Senal")
                {
                }
                field(totalCostLcy; Rec."Coste Total")
                {
                }
                field(businessLineCode; BusinessLineCode)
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
        Customer: Record Customer;
        BusinessLineMgt: Codeunit "JMC Dash Business Line";
        BusinessLineCode: Code[20];
        BusinessLineName: Text[50];
        Attendees: Integer;
        ContractedAmount: Decimal;

    trigger OnAfterGetRecord()
    begin
        BusinessLineCode := BusinessLineMgt.EventBusinessLineCode();
        BusinessLineName := BusinessLineMgt.GetName(BusinessLineCode);
        Attendees := Rec."Total Adultos" + Rec."Total Ninos";
        ContractedAmount := Rec."Importe Total Evento" - Rec."Importe Rechazado";
        if Customer."No." = Rec."Codigo Cliente" then
            exit;
        Customer.SetLoadFields(Name);
        if not Customer.Get(Rec."Codigo Cliente") then
            Clear(Customer);
    end;
}
