permissionset 53103 "JMC COST STRUCTURE"
{
    Caption = 'Structure Cost Calculation', Comment = 'ESP="Cálculo de costes de estructura"';
    Assignable = true;

    Permissions =
        table "JMC Cost Model" = X,
        tabledata "JMC Cost Model" = RIM,
        table "JMC Cost Model Line" = X,
        tabledata "JMC Cost Model Line" = RIMD,
        table "JMC Cost Calculation Detail" = X,
        tabledata "JMC Cost Calculation Detail" = rimd,
        table "JMC Personnel Deduction" = X,
        tabledata "JMC Personnel Deduction" = RIMD,
        table "JMC Cost Priority Factor" = X,
        tabledata "JMC Cost Priority Factor" = RIMD,
        table "JMC C01 Cost History" = X,
        tabledata "JMC C01 Cost History" = RIM,
        tabledata "JMC Payroll History Entry" = r,
        tabledata "JMC Payroll Import Header" = r,
        tabledata "JMC Payroll Import Line" = r,
        tabledata "JMC Payroll Import Entry" = r,
        tabledata "JMC Payroll Posting Detail" = r,
        tabledata "JMC Payroll Ledger Link" = r,
        tabledata "Gen. Journal Line" = r,
        table "JMC Payroll Account Buffer" = X,
        tabledata "JMC Payroll Account Buffer" = RIMD,
        page "JMC Cost Model Card" = X,
        page "JMC Cost Model Lines" = X,
        page "JMC Resource Cost Distribution" = X,
        page "JMC Cost Priority Factors" = X,
        page "JMC Cost Model Simulator" = X,
        page "JMC Cost Simulation Lookup" = X,
        page "JMC Cost Calculation Detail" = X,
        page "JMC Cost Detail Analysis" = X,
        page "JMC Personnel Deductions" = X,
        page "JMC C01 Cost History" = X,
        report "JMC Calculate Model Costs" = X,
        report "JMC Clear PI Structure Costs" = X,
        codeunit "JMC Cost Model Calculation" = X,
        codeunit "JMC Payroll Reconciliation" = X,
        codeunit "JMC Structure Recipe Costs" = X,
        codeunit "JMC Cost Calculation Detail" = X;
}
