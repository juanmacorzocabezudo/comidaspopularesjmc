page 53139 "JMC Resource Departments"
{
    Caption = 'Resource Departments', Comment = 'ESP="Departamentos de recursos"';
    PageType = List;
    SourceTable = "JMC Resource Department";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("JMC Code"; Rec."JMC Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the department code.', Comment = 'ESP="Especifica el código del departamento."';
                }
                field("JMC Description"; Rec."JMC Description")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the department description.', Comment = 'ESP="Especifica la descripción del departamento."';
                }
            }
        }
    }
}
