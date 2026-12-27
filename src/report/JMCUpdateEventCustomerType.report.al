report 53330 "JMC Update Event Cust. Type"
{
    Caption = 'Update Event Customer Type', Comment = 'ESP="Actualizar tipo de cliente en eventos"';
    ProcessingOnly = true;
    UsageCategory = Administration;
    ApplicationArea = All;

    dataset
    {
        dataitem(Evento; Evento)
        {
            RequestFilterFields = "Codigo Evento", "Codigo Cliente", "Fecha Evento";

            trigger OnAfterGetRecord()
            var
                Customer: Record Customer;
            begin
                TotalRecords += 1;

                if (Evento."JMC Customer Type" <> '') and not OverwriteExisting then begin
                    SkippedRecords += 1;
                    exit;
                end;

                if (Evento."Codigo Cliente" = '') or not Customer.Get(Evento."Codigo Cliente") or (Customer."JMC Customer Type" = '') then begin
                    SkippedRecords += 1;
                    exit;
                end;

                if Evento."JMC Customer Type" = Customer."JMC Customer Type" then begin
                    SkippedRecords += 1;
                    exit;
                end;

                Evento."JMC Customer Type" := Customer."JMC Customer Type";
                Evento.Modify(false);
                UpdatedRecords += 1;
            end;

            trigger OnPostDataItem()
            begin
                Message(CompletionMsg, TotalRecords, UpdatedRecords, SkippedRecords);
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options', Comment = 'ESP="Opciones"';
                    field(OverwriteExistingField; OverwriteExisting)
                    {
                        ApplicationArea = All;
                        Caption = 'Overwrite existing customer type', Comment = 'ESP="Sobrescribir tipo de cliente existente"';
                        ToolTip = 'Specifies whether events that already have a customer type are updated with the customer''s current type. If not selected, only events with an empty customer type are filled.', Comment = 'ESP="Especifica si los eventos que ya tienen tipo de cliente se actualizan con el tipo actual del cliente. Si no se marca, solo se rellenan los eventos con el tipo de cliente vacío."';
                    }
                }
            }
        }
    }

    var
        OverwriteExisting: Boolean;
        TotalRecords: Integer;
        UpdatedRecords: Integer;
        SkippedRecords: Integer;
        CompletionMsg: Label 'Process completed.\Total events: %1\Updated: %2\Skipped: %3', Comment = 'ESP="Proceso completado.\Total eventos: %1\Actualizados: %2\Omitidos: %3"';
}
