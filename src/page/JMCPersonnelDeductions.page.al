page 53138 "JMC Personnel Deductions"
{
    Caption = 'Fixed Personnel Deductions', Comment = 'ESP="Descuentos de personal fijo"';
    PageType = List;
    SourceTable = "JMC Personnel Deduction";
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(JMCDeductions)
            {
                field("JMC Resource No."; Rec."JMC Resource No.") { ApplicationArea = All; }
                field("JMC Resource Name"; Rec."JMC Resource Name") { ApplicationArea = All; }
                field("JMC Annual Amount"; Rec."JMC Annual Amount") { ApplicationArea = All; }
            }
        }

    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec."JMC Model Code" := JMCModelCode;
    end;

    procedure SetModel(jmcModelCode: Code[20])
    begin
        JMCModelCode := jmcModelCode;
        Rec.SetRange("JMC Model Code", jmcModelCode);
    end;

    var
        JMCModelCode: Code[20];
}
