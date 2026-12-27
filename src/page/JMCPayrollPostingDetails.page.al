page 53163 "JMC Payroll Posting Details"
{
    Caption = 'Payroll - Resource Entries', Comment = 'ESP="Nóminas - Asientos por recursos"';
    PageType = List;
    SourceTable = "JMC Payroll Posting Detail";
    UsageCategory = Lists;
    ApplicationArea = All;
    AccessByPermission = tabledata "JMC Payroll Import Header" = R;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(ImportNo; Rec."JMC Import No.") { ApplicationArea = All; }
                field(ImportLineNo; Rec."JMC Import Line No.") { ApplicationArea = All; }
                field(EntryLineNo; Rec."JMC Entry Line No.") { ApplicationArea = All; }
                field(PostingDate; Rec."JMC Posting Date") { ApplicationArea = All; }
                field(ResourceNo; Rec."JMC Resource No.") { ApplicationArea = All; }
                field(GestoriaID; Rec."JMC Gestoría ID") { ApplicationArea = All; }
                field(PayType; Rec."JMC Pay Type") { ApplicationArea = All; }
                field(AccountNo; Rec."JMC G/L Account No.") { ApplicationArea = All; }
                field(Concept; Rec."JMC Concept Type") { ApplicationArea = All; }
                field(Description; Rec."JMC Description") { ApplicationArea = All; }
                field(Debit; Rec."JMC Debit Amount") { ApplicationArea = All; }
                field(Credit; Rec."JMC Credit Amount") { ApplicationArea = All; }
                field(Amount; Rec."JMC Amount") { ApplicationArea = All; }
                field(SourceColumn; Rec."JMC Source Column") { ApplicationArea = All; }
                field(DocumentNo; Rec."JMC Document No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        jmcHeader: Record "JMC Payroll Import Header";
        jmcAccessErr: Label 'You do not have permission to view payroll information.', Comment = 'ESP="No tiene permiso para consultar la información de nóminas."';
    begin
        if not jmcHeader.ReadPermission() then
            Error(jmcAccessErr);
    end;
}
