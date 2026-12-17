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
            field("JMC Cost Type"; Rec."JMC Cost Type")
            {
                ApplicationArea = All;
            }
            field("JMC Department Code"; Rec."JMC Department Code")
            {
                ApplicationArea = All;
            }
            field("JMC Task"; Rec."JMC Task")
            {
                ApplicationArea = All;
            }
            field(JMCBlocked; Rec.Blocked)
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(JMCImportResourceDetails)
            {
                ApplicationArea = All;
                Caption = 'Update Resources from Excel', Comment = 'ESP="Actualizar recursos desde Excel"';
                ToolTip = 'Updates resource payroll ID, cost type, department, task and blocked status from the Recurso sheet.', Comment = 'ESP="Actualiza el ID Gestoría, tipo de coste, departamento, tarea y estado de bloqueo de los recursos desde la hoja Recurso."';
                Image = ImportExcel;
                RunObject = report "JMC Import Resource Details";
            }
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