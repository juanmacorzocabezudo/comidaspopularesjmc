page 53189 "JMC Dash Requisition Lines"
{
    Caption = 'Dashboard Requisition Lines', Comment = 'ESP="Dashboard hoja de demanda"';
    APIVersion = 'v1.0';
    APIPublisher = 'juanMariaCorzo';
    APIGroup = 'dashboard';

    EntityCaption = 'Requisition Line', Comment = 'ESP="Línea de hoja de demanda"';
    EntitySetCaption = 'Requisition Lines', Comment = 'ESP="Líneas de hoja de demanda"';
    EntityName = 'requisitionLine';
    EntitySetName = 'requisitionLines';

    PageType = API;
    SourceTable = "Requisition Line";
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
                field(worksheetTemplateName; Rec."Worksheet Template Name")
                {
                }
                field(journalBatchName; Rec."Journal Batch Name")
                {
                }
                field(lineNo; Rec."Line No.")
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
                field(quantity; Rec.Quantity)
                {
                }
                field(neededQuantity; Rec.AGRALACantidadNecesaria)
                {
                }
                field(stockQuantity; Rec.AGRALAStock)
                {
                }
                field(purchaseOrdersQuantity; Rec.AGRALACantidadPedidosCompra)
                {
                }
                field(differenceQuantity; Rec.AGRALADiferencia)
                {
                }
                field(safetyStockQuantity; Rec.AlxSafetyStockQuantity)
                {
                }
                field(vendorNo; Rec."Vendor No.")
                {
                }
                field(vendorName; Rec.AGRALANombreProveedor)
                {
                }
                field(directUnitCost; Rec."Direct Unit Cost")
                {
                }
                field(dueDate; Rec."Due Date")
                {
                }
                field(orderDate; Rec."Order Date")
                {
                }
                field(eventNo; Rec.Evento)
                {
                }
                field(demandOriginNo; Rec.AGRALAOrigenDemanda)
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
        BusinessLineMgt: Codeunit "JMC Dash Business Line";
        BusinessLineName: Text[50];

    trigger OnAfterGetRecord()
    begin
        BusinessLineName := BusinessLineMgt.GetName(Rec."Shortcut Dimension 1 Code");
    end;
}
