table 53108 "JMC Resource Department"
{
    Caption = 'Resource Department', Comment = 'ESP="Departamento de recursos"';
    DataClassification = CustomerContent;
    LookupPageId = "JMC Resource Departments";
    DrillDownPageId = "JMC Resource Departments";

    fields
    {
        field(1; "JMC Code"; Code[20])
        {
            Caption = 'Code', Comment = 'ESP="Código"';
            NotBlank = true;
        }
        field(2; "JMC Description"; Text[100])
        {
            Caption = 'Description', Comment = 'ESP="Descripción"';
        }
    }

    keys
    {
        key(PK; "JMC Code")
        {
            Clustered = true;
        }
    }

    trigger OnDelete()
    begin
        CheckResourceReferences("JMC Code");
    end;

    trigger OnRename()
    begin
        CheckResourceReferences(xRec."JMC Code");
    end;

    local procedure CheckResourceReferences(jmcDepartmentCode: Code[20])
    var
        jmcResource: Record Resource;
        jmcInUseErr: Label 'Department %1 is assigned to resource %2. Remove the assignment before deleting or renaming the department.', Comment = 'ESP="El departamento %1 está asignado al recurso %2. Quite la asignación antes de eliminar o cambiar el código del departamento."';
    begin
        jmcResource.SetRange("JMC Department Code", jmcDepartmentCode);
        if jmcResource.FindFirst() then
            Error(jmcInUseErr, jmcDepartmentCode, jmcResource."No.");
    end;
}
