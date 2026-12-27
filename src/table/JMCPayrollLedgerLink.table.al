table 53161 "JMC Payroll Ledger Link"
{
    Caption = 'Payroll Ledger Link', Comment = 'ESP="Vinculación contable de nómina"';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "JMC G/L Entry No."; Integer)
        {
            Caption = 'G/L Entry No.', Comment = 'ESP="Nº movimiento contable"';
            TableRelation = "G/L Entry"."Entry No.";
        }
        field(2; "JMC Import No."; Integer)
        {
            Caption = 'Import No.', Comment = 'ESP="Nº importación"';
            TableRelation = "JMC Payroll Import Header"."JMC No.";
        }
    }

    keys
    {
        key(PK; "JMC G/L Entry No.") { Clustered = true; }
        key(Import; "JMC Import No.") { }
    }

    trigger OnInsert()
    var
        jmcHeader: Record "JMC Payroll Import Header";
        jmcGLEntry: Record "G/L Entry";
        jmcInvalidation: Codeunit "JMC Payroll Cost Invalidation";
    begin
        TestField("JMC Import No.");
        TestField("JMC G/L Entry No.");
        jmcHeader.Get("JMC Import No.");
        jmcHeader.TestField("JMC Historical", true);
        jmcGLEntry.Get("JMC G/L Entry No.");
        jmcGLEntry.TestField(Reversed, false);
        jmcGLEntry.TestField("JMC Payroll Import No.", 0);
        jmcInvalidation.Invalidate();
    end;

    trigger OnDelete()
    var
        jmcInvalidation: Codeunit "JMC Payroll Cost Invalidation";
    begin
        jmcInvalidation.Invalidate();
    end;
}
