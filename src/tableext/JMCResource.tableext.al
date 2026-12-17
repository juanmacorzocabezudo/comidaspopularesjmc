tableextension 53112 "JMC Resource" extends Resource
{
    fields
    {
        field(53101; "JMC Gestoría ID"; Code[20])
        {
            Caption = 'Gestoría ID', Comment = 'ESP="ID Gestoría"';
            DataClassification = CustomerContent;
        }
        field(53102; "JMC Cost Type"; Enum "JMC Cost Type")
        {
            Caption = 'Cost Type', Comment = 'ESP="Tipo coste"';
            DataClassification = CustomerContent;
            ValuesAllowed = " ", Fixed, Variable;
        }
        field(53103; "JMC Department Code"; Code[20])
        {
            Caption = 'Department', Comment = 'ESP="Departamento"';
            ToolTip = 'Specifies the resource department.', Comment = 'ESP="Especifica el departamento del recurso."';
            DataClassification = CustomerContent;
            TableRelation = "JMC Resource Department"."JMC Code";
        }
        field(53104; "JMC Task"; Text[100])
        {
            Caption = 'Task', Comment = 'ESP="Tarea"';
            ToolTip = 'Specifies the resource task.', Comment = 'ESP="Especifica la tarea del recurso."';
            DataClassification = CustomerContent;
        }
    }
}
