page 53155 "JMC Payroll Import"
{
    Caption = 'Payroll Import', Comment = 'ESP="Importación nóminas"';
    PageType = Document;
    SourceTable = "JMC Payroll Import Header";
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General', Comment = 'ESP="General"';
                Editable = PageEditable;

                field(No; Rec."JMC No.") { }
                field(Description; Rec."JMC Description") { }
                field(Month; Rec."JMC Month") { ApplicationArea = All; }
                field(Year; Rec."JMC Year") { ApplicationArea = All; }
                field(Historical; Rec."JMC Historical") { }
                field(Status; Rec."JMC Status")
                {
                    StyleExpr = StatusStyle;
                }
                field(FileName; Rec."JMC File Name") { }
                field(ImportDateTime; Rec."JMC Import DateTime") { }
                field(ImportedBy; Rec."JMC Imported By") { }
                field(DateFrom; Rec."JMC Date From") { }
                field(DateTo; Rec."JMC Date To") { }
            }
            group(Totals)
            {
                Caption = 'Totals', Comment = 'ESP="Totales"';

                field(NoOfLines; Rec."JMC No. of Lines") { }
                field(NoOfErrors; Rec."JMC No. of Errors")
                {
                    Style = Unfavorable;
                    StyleExpr = HasErrors;
                }
                field(NoOfWarnings; Rec."JMC No. of Warnings")
                {
                    Style = Ambiguous;
                    StyleExpr = HasWarnings;
                }
                field(NoOfPending; Rec."JMC No. of Pending") { }
                field(TotalGross; Rec."JMC Total Gross") { }
                field(ExcelTotalGross; Rec."JMC Excel Total Gross") { }
                field(TotalCompanySS; Rec."JMC Total Company SS") { }
                field(ExcelTotalCompanySS; Rec."JMC Excel Total Company SS") { }
                field(TotalNetPay; Rec."JMC Total Net Pay") { }
                field(ExcelTotalNetPay; Rec."JMC Excel Total Net Pay") { }
                field(TotalsMismatch; Rec."JMC Totals Mismatch")
                {
                    Style = Unfavorable;
                    StyleExpr = HasTotalsMismatch;
                }
            }
            part(AccountTotals; "JMC Payroll Account Totals")
            {
                Caption = 'Global Proposed Entry', Comment = 'ESP="Propuesta de asiento global"';
                ApplicationArea = All;
            }
            part(PayrollLines; "JMC Payroll Import Lines")
            {
                SubPageLink = "JMC Import No." = field("JMC No.");
                UpdatePropagation = Both;
                Editable = PageEditable;
            }
            part(PayrollEntries; "JMC Payroll Import Entries")
            {
                Provider = PayrollLines;
                SubPageLink = "JMC Import No." = field("JMC Import No."), "JMC Import Line No." = field("JMC Line No.");
                UpdatePropagation = Both;
                Editable = PageEditable;
            }
            group(Journal)
            {
                Caption = 'Journal', Comment = 'ESP="Diario"';

                field(JournalTemplateName; Rec."JMC Journal Template Name") { }
                field(JournalBatchName; Rec."JMC Journal Batch Name") { }
                field(FirstDocumentNo; Rec."JMC First Document No.") { }
                field(LastDocumentNo; Rec."JMC Last Document No.") { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ArchiveHistory)
            {
                Caption = 'Archive Payroll History', Comment = 'ESP="Consolidar histórico de nóminas"';
                ToolTip = 'Save the detailed payroll entries as immutable auxiliary history without posting to the general ledger.', Comment = 'ESP="Guarda los asientos desglosados como histórico auxiliar cerrado sin registrar en contabilidad."';
                Image = Archive;
                Enabled = PageEditable and Rec."JMC Historical";
                Visible = Rec."JMC Historical";

                trigger OnAction()
                var
                    jmcPayrollImportMgt: Codeunit "JMC Payroll Import Mgt.";
                begin
                    CurrPage.SaveRecord();
                    jmcPayrollImportMgt.ArchiveHistory(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ImportExcel)
            {
                Caption = 'Import Excel', Comment = 'ESP="Importar Excel"';
                ToolTip = 'Import the Excel file of the payroll provider. The current lines are replaced.', Comment = 'ESP="Importa el Excel de la asesoría. Se sustituyen las líneas actuales."';
                Image = ImportExcel;
                Enabled = PageEditable;

                trigger OnAction()
                var
                    jmcPayrollImportMgt: Codeunit "JMC Payroll Import Mgt.";
                begin
                    CurrPage.SaveRecord();
                    jmcPayrollImportMgt.ImportExcel(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ValidateImport)
            {
                Caption = 'Validate', Comment = 'ESP="Validar"';
                ToolTip = 'Create the proposed entry of the payrolls that do not have one and check all the payrolls. Existing proposed entries and manual changes are kept.', Comment = 'ESP="Crea la propuesta de asiento de las nóminas que no la tienen y comprueba todas las nóminas. Las propuestas existentes y los cambios manuales se mantienen."';
                Image = CheckList;
                Enabled = PageEditable;

                trigger OnAction()
                var
                    jmcPayrollImportMgt: Codeunit "JMC Payroll Import Mgt.";
                begin
                    CurrPage.SaveRecord();
                    jmcPayrollImportMgt.ValidateImport(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(RegenerateAllEntries)
            {
                Caption = 'Regenerate All Entries', Comment = 'ESP="Regenerar todos los asientos"';
                ToolTip = 'Recreate the proposed entries for all payrolls in this import from the Excel amounts and concept setup. Manual changes are lost.', Comment = 'ESP="Vuelve a crear las propuestas de asiento de todas las nóminas de esta importación a partir de los importes del Excel y la configuración de conceptos. Se pierden los cambios manuales."';
                Image = Refresh;
                Enabled = PageEditable;

                trigger OnAction()
                var
                    jmcPayrollImportMgt: Codeunit "JMC Payroll Import Mgt.";
                begin
                    CurrPage.SaveRecord();
                    jmcPayrollImportMgt.RegenerateAllEntries(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(CreateJournal)
            {
                Caption = 'Create Journal', Comment = 'ESP="Crear diario"';
                ToolTip = 'Create one consolidated line per G/L account for this import, dated with its latest payroll payment date. The lines are not posted.', Comment = 'ESP="Crea una línea consolidada por cuenta contable para esta importación, con la fecha de cobro más reciente de sus nóminas. Las líneas no se registran."';
                Image = GeneralLedger;
                Enabled = PageEditable and not Rec."JMC Historical";

                trigger OnAction()
                var
                    jmcPayrollImportMgt: Codeunit "JMC Payroll Import Mgt.";
                begin
                    CurrPage.SaveRecord();
                    jmcPayrollImportMgt.CreateJournal(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(MarkProcessed)
            {
                Caption = 'Mark as Processed', Comment = 'ESP="Marcar como procesado"';
                ToolTip = 'Mark the payroll import as processed once the journal has been posted.', Comment = 'ESP="Marca la importación de nóminas como procesada una vez registrado el diario."';
                Image = Completed;
                Enabled = not Rec."JMC Historical";

                trigger OnAction()
                var
                    jmcPayrollImportMgt: Codeunit "JMC Payroll Import Mgt.";
                begin
                    jmcPayrollImportMgt.MarkProcessed(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(ShowIssues)
            {
                Caption = 'Show Errors', Comment = 'ESP="Ver errores"';
                ToolTip = 'Show only the payrolls with errors or warnings.', Comment = 'ESP="Muestra solo las nóminas con errores o avisos."';
                Image = ErrorLog;

                trigger OnAction()
                begin
                    CurrPage.PayrollLines.Page.SetIssueFilter(true);
                end;
            }
            action(ShowAll)
            {
                Caption = 'Show All', Comment = 'ESP="Ver todas"';
                ToolTip = 'Show all the payrolls.', Comment = 'ESP="Muestra todas las nóminas."';
                Image = AllLines;

                trigger OnAction()
                begin
                    CurrPage.PayrollLines.Page.SetIssueFilter(false);
                end;
            }
        }
        area(Navigation)
        {
            action(ResourceEntry)
            {
                Caption = 'Resource Entries', Comment = 'ESP="Asientos por recursos"';
                ToolTip = 'Show all resource entry lines generated for this import. Open a payroll entry from the list to correct it before creating the journal.', Comment = 'ESP="Muestra todas las líneas de asiento por recurso generadas para esta importación. Abra un asiento de nómina desde el listado para corregirlo antes de crear el diario."';
                ApplicationArea = All;
                Image = Entries;

                trigger OnAction()
                var
                    jmcPayrollEntry: Record "JMC Payroll Import Entry";
                begin
                    CurrPage.SaveRecord();
                    jmcPayrollEntry.SetRange("JMC Import No.", Rec."JMC No.");
                    Page.RunModal(Page::"JMC Payroll Resource Entries", jmcPayrollEntry);
                    Rec.Get(Rec."JMC No.");
                    CurrPage.Update(false);
                end;
            }
            action(OpenJournal)
            {
                Caption = 'Open Journal', Comment = 'ESP="Abrir diario"';
                ToolTip = 'Open the general journal with the created payroll entries.', Comment = 'ESP="Abre el diario general con los asientos de nómina creados."';
                Image = Journal;
                Enabled = not Rec."JMC Historical";

                trigger OnAction()
                var
                    jmcPayrollImportMgt: Codeunit "JMC Payroll Import Mgt.";
                begin
                    jmcPayrollImportMgt.OpenJournal(Rec);
                end;
            }
            action(Setup)
            {
                Caption = 'Setup', Comment = 'ESP="Configuración"';
                ToolTip = 'Open the payroll import setup.', Comment = 'ESP="Abre la configuración de la importación de nóminas."';
                Image = Setup;
                RunObject = page "JMC Payroll Import Setup";
            }
        }
        area(Promoted)
        {
            group(Category_Process)
            {
                Caption = 'Process', Comment = 'ESP="Procesar"';

                actionref(ImportExcel_Promoted; ImportExcel) { }
                actionref(ValidateImport_Promoted; ValidateImport) { }
                actionref(RegenerateAllEntries_Promoted; RegenerateAllEntries) { }
                actionref(ArchiveHistory_Promoted; ArchiveHistory) { }
                actionref(CreateJournal_Promoted; CreateJournal) { }
                actionref(OpenJournal_Promoted; OpenJournal) { }
                actionref(MarkProcessed_Promoted; MarkProcessed) { }
            }
            group(Category_Review)
            {
                Caption = 'Review', Comment = 'ESP="Revisar"';

                actionref(ResourceEntry_Promoted; ResourceEntry) { }
                actionref(ShowIssues_Promoted; ShowIssues) { }
                actionref(ShowAll_Promoted; ShowAll) { }
            }
        }
    }

    var
        PageEditable: Boolean;
        HasErrors: Boolean;
        HasWarnings: Boolean;
        HasTotalsMismatch: Boolean;
        StatusStyle: Text;

    trigger OnAfterGetCurrRecord()
    begin
        CurrPage.AccountTotals.Page.LoadImport(Rec."JMC No.");
        PageEditable := Rec.IsEditable();
        Rec.CalcFields("JMC No. of Errors", "JMC No. of Warnings");
        HasErrors := Rec."JMC No. of Errors" <> 0;
        HasWarnings := Rec."JMC No. of Warnings" <> 0;
        HasTotalsMismatch := Rec."JMC Totals Mismatch";
        case Rec."JMC Status" of
            Rec."JMC Status"::Validated:
                StatusStyle := 'Favorable';
            Rec."JMC Status"::"Journal Created", Rec."JMC Status"::Processed, Rec."JMC Status"::"History Archived":
                StatusStyle := 'Strong';
            else
                StatusStyle := 'Standard';
        end;
    end;
}
