page 53159 "JMC Payroll Account Totals"
{
    Caption = 'Global Proposed Entry', Comment = 'ESP="Propuesta de asiento global"';
    PageType = ListPart;
    SourceTable = "JMC Payroll Account Buffer";
    SourceTableTemporary = true;
    Editable = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(AccountNo; Rec."JMC G/L Account No.")
                {
                    ToolTip = 'Shows the G/L account for the consolidated journal line.', Comment = 'ESP="Muestra la cuenta contable de la línea consolidada del diario."';
                }
                field(AccountName; Rec."JMC G/L Account Name")
                {
                    ToolTip = 'Shows the name of the G/L account.', Comment = 'ESP="Muestra el nombre de la cuenta contable."';
                }
                field(DebitAmount; Rec."JMC Debit Amount")
                {
                    ToolTip = 'Shows the net debit amount for the account.', Comment = 'ESP="Muestra el importe neto al debe de la cuenta."';
                }
                field(CreditAmount; Rec."JMC Credit Amount")
                {
                    ToolTip = 'Shows the net credit amount for the account.', Comment = 'ESP="Muestra el importe neto al haber de la cuenta."';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefreshTotals)
            {
                Caption = 'Refresh Proposal', Comment = 'ESP="Actualizar propuesta"';
                ToolTip = 'Recalculate the account totals from the saved payroll details.', Comment = 'ESP="Vuelve a calcular los totales por cuenta a partir del detalle de nóminas guardado."';
                Image = Refresh;

                trigger OnAction()
                begin
                    LoadImport(JMCImportNo);
                end;
            }
        }
    }

    var
        JMCImportNo: Integer;

    procedure LoadImport(jmcImportNo: Integer)
    var
        jmcPayrollMgt: Codeunit "JMC Payroll Import Mgt.";
    begin
        JMCImportNo := jmcImportNo;
        jmcPayrollMgt.GetAccountTotals(JMCImportNo, Rec);
        CurrPage.Update(false);
    end;
}
