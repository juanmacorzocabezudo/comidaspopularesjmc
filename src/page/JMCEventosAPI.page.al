page 53114 "JMC Eventos API"
{
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'events';

    EntityCaption = 'Event', Comment = 'ESP="Evento"';
    EntitySetCaption = 'Events', Comment = 'ESP="Eventos"';
    EntityName = 'event';
    EntitySetName = 'events';

    PageType = API;
    SourceTable = Evento;
    DelayedInsert = true;
    ODataKeyFields = SystemId;
    Editable = true;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id', Comment = 'ESP="Id"';
                    Editable = false;
                }
                field(codigoEvento; Rec."Codigo Evento")
                {
                    Caption = 'Event Code', Comment = 'ESP="Código Evento"';
                }
                field(descripcion; Rec.Descripcion)
                {
                    Caption = 'Description', Comment = 'ESP="Descripción"';
                }
                field(estado; Rec.Estado)
                {
                    Caption = 'Status', Comment = 'ESP="Estado"';
                }
                field(estadoSemaforo; EstadoSemaforoValue)
                {
                    Caption = 'Status Semaphore', Comment = 'ESP="Estado Semáforo"';
                    Editable = false;
                }
                field(fechaEvento; Rec."Fecha Evento")
                {
                    Caption = 'Event Date', Comment = 'ESP="Fecha Evento"';
                }
                field(horaEvento; Rec."Hora Evento")
                {
                    Caption = 'Event Time', Comment = 'ESP="Hora Evento"';
                }
                field(franjaHoraria; Rec."Franja horaria")
                {
                    Caption = 'Time Slot', Comment = 'ESP="Franja horaria"';
                }
                field(codigoCliente; Rec."Codigo Cliente")
                {
                    Caption = 'Customer Code', Comment = 'ESP="Código Cliente"';
                }
                field(variedadEvento; Rec."Variedad Evento")
                {
                    Caption = 'Event Variety', Comment = 'ESP="Variedad Evento"';
                }
                field(descripcionVariedadEvento; Rec."JMC Event Variety Description")
                {
                    Caption = 'Event Variety Description', Comment = 'ESP="Descripción Variedad Evento"';
                }
                field(personaContacto2; Rec."Persona de Contacto 2")
                {
                    Caption = 'Contact Person 2', Comment = 'ESP="Persona de Contacto 2"';
                }
                field(telefono2; Rec."Telefono 2")
                {
                    Caption = 'Phone 2', Comment = 'ESP="Teléfono 2"';
                }
                field(email2; Rec."E-Mail 2")
                {
                    Caption = 'E-Mail 2', Comment = 'ESP="E-Mail 2"';
                }
                field(totalAdultos; Rec."Total Adultos")
                {
                    Caption = 'Total Adults', Comment = 'ESP="Total Adultos"';
                }
                field(totalNinos; Rec."Total Ninos")
                {
                    Caption = 'Total Children', Comment = 'ESP="Total Niños"';
                }
                field(comentarios; Rec.Comentario)
                {
                    Caption = 'Comments', Comment = 'ESP="Comentario"';
                }
                field(importeTotal; Rec."Importe Total Evento")
                {
                    Caption = 'Total Amount', Comment = 'ESP="Importe Total"';
                }
                field(importeTotalIvaIncluido; Rec."Importe Total IVA Incluido")
                {
                    Caption = 'Total Amount Including VAT', Comment = 'ESP="Importe Total IVA Incluido"';
                }
                field(direccionEvento; Rec."Direccion 2")
                {
                    Caption = 'Event Address', Comment = 'ESP="Dirección Evento"';
                }
                field(provincia; Rec."Provincia 2")
                {
                    Caption = 'Event County', Comment = 'ESP="Provincia Evento"';
                }
                field(poblacion; Rec."Poblacion 2")
                {
                    Caption = 'Event City', Comment = 'ESP="Población Evento"';
                }
                field(codigoPostal; Rec."Codigo Postal 2")
                {
                    Caption = 'Event Post Code', Comment = 'ESP="Código Postal Evento"';
                }
                field(contratado; Rec.Contratado)
                {
                    Caption = 'Contracted', Comment = 'ESP="Contratado"';
                }
                field(importeRechazado; Rec."Importe Rechazado")
                {
                    Caption = 'Rejected Amount', Comment = 'ESP="Importe Rechazado"';
                }
                field(tipoEvento; Rec."Tipo Evento")
                {
                    Caption = 'Event Type', Comment = 'ESP="Tipo Evento"';
                }
                field(motivoAnulacion; Rec."Motivo Anulacion")
                {
                    Caption = 'Cancellation Reason', Comment = 'ESP="Motivo Anulación"';
                }
                field(tipoCliente; Rec."JMC Customer Type")
                {
                    Caption = 'Customer Type', Comment = 'ESP="Tipo Cliente"';
                }
                field(emailCliente; Rec."E-Mail")
                {
                    Caption = 'Customer E-Mail', Comment = 'ESP="E-Mail Cliente"';
                }
                field(telefonoCliente; Rec.Telefono)
                {
                    Caption = 'Customer Phone', Comment = 'ESP="Teléfono Cliente"';
                }
                field(fechaAlta; Rec.FechaAlta)
                {
                    Caption = 'Creation Date', Comment = 'ESP="Fecha de Alta"';
                }
                field(senalizado; Rec.Senalizado)
                {
                    Caption = 'Deposit Paid', Comment = 'ESP="Señalizado"';
                }
                field(importeSenal; Rec."Imp Senal")
                {
                    Caption = 'Deposit Amount', Comment = 'ESP="Importe Señal"';
                }
                field(fechaHoraUltimaModificacion; Rec.SystemModifiedAt)
                {
                    Caption = 'Last Modified Date Time', Comment = 'ESP="Fecha/hora última modificación"';
                    Editable = false;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CalculateEstadoSemaforo();
    end;

    var
        EstadoSemaforoValue: Integer;

    local procedure CalculateEstadoSemaforo()
    begin
        // Estado es un Option: Presupuesto=0, Aceptado=1, Rechazado=2, Anulado=3, Realizado=4, Archivado=5, EnProceso=6
        case Rec.Estado of
            0: // Presupuesto
                EstadoSemaforoValue := 0;
            1: // Aceptado
                EstadoSemaforoValue := 1;
            3: // Anulado
                EstadoSemaforoValue := 2;
            else
                EstadoSemaforoValue := -1;
        end;
    end;
}
