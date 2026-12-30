page 53201 "JMC Dash Event Res. Assign."
{
    Caption = 'Dashboard Event Resource Assignments', Comment = 'ESP="Dashboard asignación de recursos de evento"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Event Resource Assignment', Comment = 'ESP="Asignación de recurso de evento"';
    EntitySetCaption = 'Event Resource Assignments', Comment = 'ESP="Asignaciones de recursos de evento"';
    EntityName = 'eventResourceAssignment';
    EntitySetName = 'eventResourceAssignments';

    PageType = API;
    SourceTable = "Asignacion Recursos Eventos";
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
                field(lineNo; Rec."Linea Recurso Evento")
                {
                }
                field(eventDate; Evento."Fecha Evento")
                {
                }
                field(eventStatus; Evento.Estado)
                {
                }
                field(resourceNo; Rec."Codigo Recurso")
                {
                }
                field(description; Rec.Descripcion)
                {
                }
                field(eventTime; Rec."Hora Evento")
                {
                }
                field(unitOfMeasure; Rec."Unidad de Medida")
                {
                }
                field(quantity; Rec.Cantidad)
                {
                }
                field(unitCost; Rec."Coste Unitario")
                {
                }
                field(taskDone; Rec."Tarea Realizada")
                {
                }
                field(sortOrder; Rec.Orden)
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
