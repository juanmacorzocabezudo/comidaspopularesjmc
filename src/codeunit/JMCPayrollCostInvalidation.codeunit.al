codeunit 53153 "JMC Payroll Cost Invalidation"
{
    Permissions = tabledata "JMC Cost Model" = rm;

    procedure Invalidate()
    var
        jmcModel: Record "JMC Cost Model";
    begin
        if jmcModel.FindSet(true) then
            repeat
                if jmcModel."JMC Calculation Current" or jmcModel."JMC Personnel Sources Ready" then begin
                    jmcModel."JMC Calculation Current" := false;
                    jmcModel."JMC Personnel Sources Ready" := false;
                    jmcModel.Modify(false);
                end;
            until jmcModel.Next() = 0;
    end;
}
