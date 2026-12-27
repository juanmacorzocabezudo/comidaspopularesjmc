page 53161 "JMC Payroll Resource Entries"
{
    Caption = 'Payroll Resource Entry Proposals', Comment = 'ESP="Propuestas de asiento por recurso"';
    PageType = List;
    SourceTable = "JMC Payroll Import Entry";
    UsageCategory = None;
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(ImportNo; Rec."JMC Import No.") { ApplicationArea = All; }
                field(ImportLineNo; Rec."JMC Import Line No.") { ApplicationArea = All; }
                field(ResourceNo; Rec."JMC Resource No.") { ApplicationArea = All; }
                field(PaymentDate; JMCPayrollLine."JMC Posting Date")
                {
                    Caption = 'Payment Date', Comment = 'ESP="Fecha cobro"';
                    ToolTip = 'Shows the original payment date of this payroll.', Comment = 'ESP="Muestra la fecha de cobro original de esta nómina."';
                    ApplicationArea = All;
                }
                field(WorkerName; JMCPayrollLine."JMC Worker Name")
                {
                    Caption = 'Worker Name (Excel)', Comment = 'ESP="Trabajador (Excel)"';
                    ToolTip = 'Shows the worker name imported from Excel.', Comment = 'ESP="Muestra el nombre del trabajador importado del Excel."';
                    ApplicationArea = All;
                }
                field(ConceptType; Rec."JMC Concept Type") { ApplicationArea = All; }
                field(GLAccountNo; Rec."JMC G/L Account No.") { ApplicationArea = All; }
                field(GLAccountName; Rec."JMC G/L Account Name") { ApplicationArea = All; }
                field(Description; Rec."JMC Description") { ApplicationArea = All; }
                field(DebitAmount; Rec."JMC Debit Amount") { ApplicationArea = All; }
                field(CreditAmount; Rec."JMC Credit Amount") { ApplicationArea = All; }
                field(SourceColumn; Rec."JMC Source Column") { ApplicationArea = All; }
                field(GarnishmentAuthority; Rec."JMC Garnishment Authority") { ApplicationArea = All; }
                field(GarnishmentFileNo; Rec."JMC Garnishment File No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenResourceEntry)
            {
                Caption = 'Open Resource Entry', Comment = 'ESP="Abrir asiento del recurso"';
                ToolTip = 'Open the payroll of this entry line. It can be edited only before creating the journal or closing the import.', Comment = 'ESP="Abre la nómina de esta línea de asiento. Solo se puede editar antes de crear el diario o cerrar la importación."';
                ApplicationArea = All;
                Image = Entries;

                trigger OnAction()
                var
                    jmcPayrollLine: Record "JMC Payroll Import Line";
                begin
                    jmcPayrollLine.Get(Rec."JMC Import No.", Rec."JMC Import Line No.");
                    jmcPayrollLine.SetRecFilter();
                    Page.RunModal(Page::"JMC Payroll Resource Entry", jmcPayrollLine);
                    CurrPage.Update(false);
                end;
            }
        }
        area(Promoted)
        {
            actionref(OpenResourceEntry_Promoted; OpenResourceEntry) { }
        }
    }

    trigger OnOpenPage()
    var
        jmcPayrollHeader: Record "JMC Payroll Import Header";
        jmcPayrollAccessErr: Label 'You do not have permission to view payroll information.', Comment = 'ESP="No tiene permiso para consultar la información de nóminas."';
    begin
        if not jmcPayrollHeader.ReadPermission() then
            Error(jmcPayrollAccessErr);
    end;

    trigger OnAfterGetRecord()
    begin
        JMCPayrollLine.Get(Rec."JMC Import No.", Rec."JMC Import Line No.");
    end;

    var
        JMCPayrollLine: Record "JMC Payroll Import Line";
}
