page 53162 "JMC Payroll Ledger Links"
{
    Caption = 'Historical Payroll Ledger Links', Comment = 'ESP="Vinculaciones contables de nóminas históricas"';
    PageType = List;
    SourceTable = "JMC Payroll Ledger Link";
    UsageCategory = None;
    ApplicationArea = All;
    DelayedInsert = true;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(EntryNo; Rec."JMC G/L Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Select one whole posted G/L entry belonging to this payroll import.', Comment = 'ESP="Seleccione un movimiento contable registrado completo que pertenezca a esta importación de nóminas."';
                }
                field(AccountNo; JMCGLEntry."G/L Account No.")
                {
                    Caption = 'G/L Account No.', Comment = 'ESP="Nº cuenta"';
                    ToolTip = 'Shows the account of the linked G/L entry.', Comment = 'ESP="Muestra la cuenta del movimiento contable vinculado."';
                    ApplicationArea = All;
                    Editable = false;
                }
                field(PostingDate; JMCGLEntry."Posting Date")
                {
                    Caption = 'Posting Date', Comment = 'ESP="Fecha registro"';
                    ToolTip = 'Shows the posting date of the linked G/L entry.', Comment = 'ESP="Muestra la fecha de registro del movimiento contable vinculado."';
                    ApplicationArea = All;
                    Editable = false;
                }
                field(DocumentNo; JMCGLEntry."Document No.")
                {
                    Caption = 'Document No.', Comment = 'ESP="Nº documento"';
                    ToolTip = 'Shows the document number of the linked G/L entry.', Comment = 'ESP="Muestra el número de documento del movimiento contable vinculado."';
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Amount; JMCGLEntry.Amount)
                {
                    Caption = 'Amount', Comment = 'ESP="Importe"';
                    ToolTip = 'Shows the amount of the linked G/L entry.', Comment = 'ESP="Muestra el importe del movimiento contable vinculado."';
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec."JMC Import No." := JMCImportNo;
        Clear(JMCGLEntry);
    end;

    trigger OnAfterGetRecord()
    begin
        JMCGLEntry.Get(Rec."JMC G/L Entry No.");
    end;

    procedure SetImportNo(jmcImportNo: Integer)
    begin
        JMCImportNo := jmcImportNo;
    end;

    var
        JMCImportNo: Integer;
        JMCGLEntry: Record "G/L Entry";
}
