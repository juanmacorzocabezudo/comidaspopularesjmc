page 53199 "JMC Dash Event Product Lines"
{
    Caption = 'Dashboard Event Product Lines', Comment = 'ESP="Dashboard líneas de producto de evento"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Event Product Line', Comment = 'ESP="Línea de producto de evento"';
    EntitySetCaption = 'Event Product Lines', Comment = 'ESP="Líneas de producto de evento"';
    EntityName = 'eventProductLine';
    EntitySetName = 'eventProductLines';

    PageType = API;
    SourceTable = "Productos Evento";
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
                field(lineNo; Rec.Linea)
                {
                }
                field(eventDate; Evento."Fecha Evento")
                {
                }
                field(eventStatus; Evento.Estado)
                {
                }
                field(productType; Rec.Tipo)
                {
                }
                field(productCode; Rec."Codigo Producto")
                {
                }
                field(description; Rec.Descripcion)
                {
                }
                field(chapter; Rec.ImprCapitulo)
                {
                }
                field(eventTime; Rec."Hora Evento")
                {
                }
                field(unitOfMeasure; Rec."Unidad de medida")
                {
                }
                field(quantity; Rec.Cantidad)
                {
                }
                field(unitPriceExclVat; Rec.Precio)
                {
                }
                field(vatPct; Rec."% IVA")
                {
                }
                field(amountExclVatLcy; Rec.Importe)
                {
                }
                field(amountInclVatLcy; Rec."Importe IVA Incl.")
                {
                }
                field(unitCost; Rec."Coste Unitario")
                {
                }
                field(totalCost; Rec."Coste Total")
                {
                }
                field(printed; Rec.Imprime)
                {
                }
                field(comments; Rec.Comentarios)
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
        Evento: Record Evento;
        BusinessLineMgt: Codeunit "JMC Dash Business Line";
        BusinessLineCode: Code[20];
        BusinessLineName: Text[50];

    trigger OnAfterGetRecord()
    begin
        BusinessLineCode := BusinessLineMgt.EventBusinessLineCode();
        BusinessLineName := BusinessLineMgt.GetName(BusinessLineCode);
        if Evento."Codigo Evento" = Rec."Codigo Evento" then
            exit;
        Evento.SetLoadFields("Fecha Evento", Estado);
        if not Evento.Get(Rec."Codigo Evento") then
            Clear(Evento);
    end;
}
