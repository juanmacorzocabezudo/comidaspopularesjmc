tableextension 53160 "JMC Gen. Journal Line" extends "Gen. Journal Line"
{
    fields
    {
        field(53100; "JMC Resource No."; Code[20])
        {
            Caption = 'Resource Code', Comment = 'ESP="Código recurso"';
            ToolTip = 'Specifies the internal resource number carried to the G/L entry when the journal is posted.', Comment = 'ESP="Especifica el número interno de recurso que se traspasa al movimiento de contabilidad al registrar el diario."';
            DataClassification = CustomerContent;
            TableRelation = Resource."No.";
        }
        field(53101; "JMC Payroll Import No."; Integer)
        {
            Caption = 'Payroll Import No.', Comment = 'ESP="Nº importación de nóminas"';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }
}