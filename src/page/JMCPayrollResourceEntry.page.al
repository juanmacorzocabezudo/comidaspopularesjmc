page 53160 "JMC Payroll Resource Entry"
{
    Caption = 'Resource Entry', Comment = 'ESP="Asiento por recurso"';
    PageType = Card;
    SourceTable = "JMC Payroll Import Line";
    DataCaptionFields = "JMC Resource No.", "JMC Resource Name", "JMC Posting Date";
    UsageCategory = None;
    ApplicationArea = All;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General', Comment = 'ESP="General"';

                field(ImportNo; Rec."JMC Import No.") { ApplicationArea = All; }
                field(ExcelRowNo; Rec."JMC Excel Row No.") { ApplicationArea = All; }
                field(WorkerName; Rec."JMC Worker Name") { ApplicationArea = All; Editable = false; }
                field(GestoriaID; Rec."JMC Gestoría ID") { ApplicationArea = All; }
                field(ResourceNo; Rec."JMC Resource No.") { ApplicationArea = All; }
                field(ResourceName; Rec."JMC Resource Name") { ApplicationArea = All; }
                field(PayType; Rec."JMC Pay Type") { ApplicationArea = All; Editable = false; }
                field(PostingDate; Rec."JMC Posting Date") { ApplicationArea = All; }
                field(Description; Rec."JMC Description") { ApplicationArea = All; }
                field(ValidationStatus; Rec."JMC Validation Status") { ApplicationArea = All; }
                field(ValidationMessage; Rec."JMC Validation Message")
                {
                    ApplicationArea = All;
                    MultiLine = true;
                }
            }
            group(Totals)
            {
                Caption = 'Totals', Comment = 'ESP="Totales"';

                field(TotalDebit; Rec."JMC Total Debit") { ApplicationArea = All; }
                field(TotalCredit; Rec."JMC Total Credit") { ApplicationArea = All; }
                field(EntryBalance; Rec."JMC Entry Balance") { ApplicationArea = All; }
            }
            part(PayrollEntries; "JMC Payroll Import Entries")
            {
                ApplicationArea = All;
                SubPageLink = "JMC Import No." = field("JMC Import No."), "JMC Import Line No." = field("JMC Line No.");
                UpdatePropagation = Both;
            }
        }
    }

    trigger OnOpenPage()
    var
        jmcPayrollHeader: Record "JMC Payroll Import Header";
    begin
        jmcPayrollHeader.Get(Rec."JMC Import No.");
        CurrPage.Editable(jmcPayrollHeader.IsEditable());
    end;
}
