pageextension 53137 "JMC Resource List" extends "Resource List"
{
    layout
    {
        addafter(Name)
        {
            field("JMC Gestoría ID"; Rec."JMC Gestoría ID")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(JMCImportGestoriaIDs)
            {
                ApplicationArea = All;
                Caption = 'Import Payroll IDs', Comment = 'ESP="Importar ID Gestoría"';
                ToolTip = 'Updates resource payroll IDs from the Recurso sheet of an Excel file.', Comment = 'ESP="Actualiza los ID Gestoría de los recursos desde la hoja Recurso de un Excel."';
                Image = ImportExcel;
                RunObject = report "JMC Import Resource Gestoria";
            }
        }
    }
}