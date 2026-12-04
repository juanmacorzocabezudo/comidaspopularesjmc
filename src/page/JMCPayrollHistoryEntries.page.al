page 53158 "JMC Payroll History Entries"
{
    Caption = 'Payroll History Entries', Comment = 'ESP="Movimientos históricos de nóminas"';
    PageType = List;
    SourceTable = "JMC Payroll History Entry";
    UsageCategory = History;
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(PostingDate; Rec."JMC Posting Date") { }
                field(ResourceNo; Rec."JMC Resource No.") { }
                field(GLAccountNo; Rec."JMC G/L Account No.") { }
                field(ConceptType; Rec."JMC Concept Type") { }
                field(Description; Rec."JMC Description") { }
                field(DebitAmount; Rec."JMC Debit Amount") { }
                field(CreditAmount; Rec."JMC Credit Amount") { }
                field(Amount; Rec."JMC Amount") { }
                field(PayType; Rec."JMC Pay Type") { }
                field(GestoriaID; Rec."JMC Gestoría ID") { }
                field(ImportNo; Rec."JMC Import No.") { }
                field(ImportLineNo; Rec."JMC Import Line No.") { }
                field(LineNo; Rec."JMC Line No.") { }
                field(SourceColumn; Rec."JMC Source Column") { }
                field(GlobalDimension1; Rec."JMC Global Dimension 1 Code") { }
                field(GlobalDimension2; Rec."JMC Global Dimension 2 Code") { }
            }
        }
    }
}