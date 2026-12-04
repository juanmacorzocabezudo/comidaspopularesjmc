table 53158 "JMC Payroll History Entry"
{
    Caption = 'Payroll History Entry', Comment = 'ESP="Movimiento histórico de nómina"';
    DataClassification = CustomerContent;
    DrillDownPageId = "JMC Payroll History Entries";
    LookupPageId = "JMC Payroll History Entries";

    fields
    {
        field(1; "JMC Import No."; Integer)
        {
            Caption = 'Import No.', Comment = 'ESP="Nº importación"';
            TableRelation = "JMC Payroll Import Header"."JMC No.";
        }
        field(2; "JMC Import Line No."; Integer)
        {
            Caption = 'Payroll Line No.', Comment = 'ESP="Nº línea nómina"';
            TableRelation = "JMC Payroll Import Line"."JMC Line No." where("JMC Import No." = field("JMC Import No."));
        }
        field(3; "JMC Line No."; Integer)
        {
            Caption = 'Entry Line No.', Comment = 'ESP="Nº línea asiento"';
        }
        field(4; "JMC Posting Date"; Date)
        {
            Caption = 'Posting Date', Comment = 'ESP="Fecha registro"';
        }
        field(5; "JMC Resource No."; Code[20])
        {
            Caption = 'Resource Code', Comment = 'ESP="Código recurso"';
            TableRelation = Resource."No.";
        }
        field(6; "JMC G/L Account No."; Code[20])
        {
            Caption = 'G/L Account No.', Comment = 'ESP="Nº cuenta"';
            TableRelation = "G/L Account"."No.";
        }
        field(7; "JMC Concept Type"; Enum "JMC Payroll Concept Type")
        {
            Caption = 'Concept Type', Comment = 'ESP="Tipo concepto"';
        }
        field(8; "JMC Description"; Text[100])
        {
            Caption = 'Description', Comment = 'ESP="Descripción"';
        }
        field(9; "JMC Amount"; Decimal)
        {
            Caption = 'Amount', Comment = 'ESP="Importe"';
            AutoFormatType = 1;
        }
        field(10; "JMC Debit Amount"; Decimal)
        {
            Caption = 'Debit Amount', Comment = 'ESP="Importe debe"';
            AutoFormatType = 1;
        }
        field(11; "JMC Credit Amount"; Decimal)
        {
            Caption = 'Credit Amount', Comment = 'ESP="Importe haber"';
            AutoFormatType = 1;
        }
        field(12; "JMC Gestoría ID"; Code[20])
        {
            Caption = 'Gestoría ID', Comment = 'ESP="ID Gestoría"';
        }
        field(13; "JMC Pay Type"; Code[20])
        {
            Caption = 'Pay Type', Comment = 'ESP="Tipo paga"';
        }
        field(14; "JMC Source Column"; Enum "JMC Payroll Excel Column")
        {
            Caption = 'Source Column', Comment = 'ESP="Columna origen"';
        }
        field(15; "JMC Global Dimension 1 Code"; Code[20])
        {
            CaptionClass = '1,1,1';
            Caption = 'Global Dimension 1 Code', Comment = 'ESP="Cód. dimensión global 1"';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1));
        }
        field(16; "JMC Global Dimension 2 Code"; Code[20])
        {
            CaptionClass = '1,2,1';
            Caption = 'Global Dimension 2 Code', Comment = 'ESP="Cód. dimensión global 2"';
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(2));
        }
    }

    keys
    {
        key(PK; "JMC Import No.", "JMC Import Line No.", "JMC Line No.") { }
        key(ResourceDate; "JMC Resource No.", "JMC Posting Date", "JMC G/L Account No.")
        {
            SumIndexFields = "JMC Amount";
        }
        key(AccountDate; "JMC G/L Account No.", "JMC Posting Date", "JMC Resource No.")
        {
            SumIndexFields = "JMC Amount";
        }
    }
}