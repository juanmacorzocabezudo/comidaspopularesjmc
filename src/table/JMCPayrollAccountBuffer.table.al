table 53160 "JMC Payroll Account Buffer"
{
    Caption = 'Payroll Account Total', Comment = 'ESP="Total de nóminas por cuenta"';
    DataClassification = CustomerContent;
    TableType = Temporary;

    fields
    {
        field(1; "JMC G/L Account No."; Code[20])
        {
            Caption = 'G/L Account No.', Comment = 'ESP="Nº cuenta"';
        }
        field(2; "JMC G/L Account Name"; Text[100])
        {
            Caption = 'G/L Account Name', Comment = 'ESP="Nombre cuenta"';
        }
        field(3; "JMC Amount"; Decimal)
        {
            Caption = 'Amount', Comment = 'ESP="Importe"';
            AutoFormatType = 1;
        }
        field(4; "JMC Debit Amount"; Decimal)
        {
            Caption = 'Debit Amount', Comment = 'ESP="Importe debe"';
            AutoFormatType = 1;
        }
        field(5; "JMC Credit Amount"; Decimal)
        {
            Caption = 'Credit Amount', Comment = 'ESP="Importe haber"';
            AutoFormatType = 1;
        }
    }

    keys
    {
        key(PK; "JMC G/L Account No.")
        {
            Clustered = true;
        }
    }
}
