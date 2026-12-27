table 53102 "JMC Cost Model"
{
    Caption = 'Structure Calculation', Comment = 'ESP="Cálculo de estructura"';
    DataClassification = CustomerContent;
    Permissions = tabledata "JMC Cost Calculation Detail" = R;
    LookupPageId = "JMC Cost Model Card";
    DrillDownPageId = "JMC Cost Model Card";

    fields
    {
        field(1; "JMC Code"; Code[20])
        {
            Caption = 'Code', Comment = 'ESP="Código"';
            Editable = false;
            NotBlank = true;
        }
        field(2; "JMC Description"; Text[2048])
        {
            Caption = 'Description', Comment = 'ESP="Descripción"';
            ToolTip = 'Specifies the description of the cost model.', Comment = 'ESP="Especifica la descripción del modelo de costes."';
        }
        field(10; "JMC Total Structure Cost"; Decimal)
        {
            Caption = 'Total Structure Cost', Comment = 'ESP="Gasto de estructura total"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Shows configured accounting and Cronus structure expenses excluding people, plus fixed personnel and positive unapplied variable payroll. Direct personnel is not added.', Comment = 'ESP="Muestra los gastos de estructura configurados de contabilidad y Cronus excluyendo personas, más el personal fijo y las nóminas variables positivas no aplicadas. No se añade el personal directo."';

            trigger OnValidate()
            begin
                RecalculateAllocations();
            end;
        }
        field(11; "JMC Catering Structure Pct."; Decimal)
        {
            Caption = 'Catering Structure %', Comment = 'ESP="% estructura Catering"';
            DecimalPlaces = 2 : 2;
            MinValue = 0;
            MaxValue = 100;
            Editable = false;
            ToolTip = 'Specifies the Catering share of production and direct personnel costs.', Comment = 'ESP="Indica la proporción de Catering sobre los costes de producción y personal directo."';

            trigger OnValidate()
            begin
                RecalculateAllocations();
            end;
        }
        field(12; "JMC Industry Structure Pct."; Decimal)
        {
            Caption = 'Industry Structure %', Comment = 'ESP="% estructura Alimentación"';
            DecimalPlaces = 2 : 2;
            MinValue = 0;
            MaxValue = 100;
            Editable = false;
            ToolTip = 'Specifies the Alimentacion share of production and direct personnel costs.', Comment = 'ESP="Indica la proporción de Alimentación sobre los costes de producción y personal directo."';

            trigger OnValidate()
            begin
                RecalculateAllocations();
            end;
        }
        field(13; "JMC Catering Allocation"; Decimal)
        {
            Caption = 'Catering Allocation', Comment = 'ESP="Reparto Catering"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Shows the industrial and management structure allocation to Catering plus its fixed personnel share, without adding direct costs.', Comment = 'ESP="Muestra el reparto industrial y de gestión de Catering más su parte de personal fijo, sin añadir costes directos."';
        }
        field(14; "JMC Industry Allocation"; Decimal)
        {
            Caption = 'Industry Allocation', Comment = 'ESP="Reparto Alimentación"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Shows the industrial and management structure allocation to Industry plus its fixed personnel share, without adding direct costs.', Comment = 'ESP="Muestra el reparto industrial y de gestión de Alimentación más su parte de personal fijo, sin añadir costes directos."';
        }
        field(20; "JMC Starting Date"; Date)
        {
            Caption = 'Calculation Starting Date', Comment = 'ESP="Fecha inicial del cálculo"';
            Editable = false;
        }
        field(21; "JMC Ending Date"; Date)
        {
            Caption = 'Calculation Ending Date', Comment = 'ESP="Fecha final del cálculo"';
            Editable = false;
        }
        field(22; "JMC Account Filter"; Text[250])
        {
            Caption = 'Calculation Account Filter', Comment = 'ESP="Filtro de cuentas del cálculo"';
            Editable = false;
        }
        field(23; "JMC Calculated At"; DateTime)
        {
            Caption = 'Calculated At', Comment = 'ESP="Fecha y hora del cálculo"';
            Editable = false;
        }
        field(24; "JMC Calculation Current"; Boolean)
        {
            Caption = 'Model Unchanged Since Calculation', Comment = 'ESP="Modelo sin cambios desde el cálculo"';
            Editable = false;
            ToolTip = 'Indicates that model inputs have not changed. Later changes to ledger entries or recipes are not monitored; calculate all costs to refresh source data.', Comment = 'ESP="Indica que no han cambiado los datos del modelo. No se supervisan cambios posteriores en movimientos o recetas; calcule todos los costes para actualizar las fuentes."';
        }
        field(25; "JMC Fixed Industrial Fund"; Decimal)
        {
            Caption = 'Fixed Industrial Cost', Comment = 'ESP="Coste industrial fijo"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(26; "JMC Variable Industrial Fund"; Decimal)
        {
            Caption = 'Variable Industrial Cost', Comment = 'ESP="Coste industrial variable"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(27; "JMC Fixed Management Fund"; Decimal)
        {
            Caption = 'Fixed Management Cost', Comment = 'ESP="Coste de gestión fijo"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(28; "JMC Variable Management Fund"; Decimal)
        {
            Caption = 'Variable Management Cost', Comment = 'ESP="Coste de gestión variable"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(29; "JMC Sales Pending Industrial"; Decimal)
        {
            Caption = 'Unallocated Industrial', Comment = 'ESP="Industrial pendiente de reparto"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(30; "JMC Sales Pending Management"; Decimal)
        {
            Caption = 'Unallocated Management', Comment = 'ESP="Gestión pendiente de reparto"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(31; "JMC Recipe Pending Industrial"; Decimal)
        {
            Caption = 'Recipe: Unallocated Industrial', Comment = 'ESP="Receta: industrial pendiente de reparto"';
            ObsoleteState = Pending;
            ObsoleteReason = 'The cost model no longer has an allocation against recipe.';
            ObsoleteTag = '27.5.0.50';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(32; "JMC Recipe Pending Management"; Decimal)
        {
            Caption = 'Recipe: Unallocated Management', Comment = 'ESP="Receta: gestión pendiente de reparto"';
            ObsoleteState = Pending;
            ObsoleteReason = 'The cost model no longer has an allocation against recipe.';
            ObsoleteTag = '27.5.0.50';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(33; "JMC Catering Production Cost"; Decimal)
        {
            Caption = 'Catering Production Cost', Comment = 'ESP="Coste de producción Catering"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Shows Catering production including direct personnel and machine costs from assemblies and eligible events. Direct personnel is also shown separately for analysis and must not be added again.', Comment = 'ESP="Muestra la producción de Catering incluidos el personal directo y las máquinas de ensamblados y eventos válidos. El personal directo se muestra también por separado para su análisis y no debe sumarse de nuevo."';
        }
        field(34; "JMC Industry Production Cost"; Decimal)
        {
            Caption = 'Industry Production Cost', Comment = 'ESP="Coste de producción Alimentación"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Shows Alimentacion production including direct personnel and machine costs from selected posted assemblies. Direct personnel is also shown separately for analysis and must not be added again.', Comment = 'ESP="Muestra la producción de Alimentación incluidos el personal directo y las máquinas de los ensamblados registrados seleccionados. El personal directo se muestra también por separado para su análisis y no debe sumarse de nuevo."';
        }
        field(35; "JMC Production Dimension"; Code[20])
        {
            Caption = 'Production Classification', Comment = 'ESP="Clasificación de producción"';
            Editable = false;
        }
        field(36; "JMC Fixed Resource Cost"; Decimal)
        {
            Caption = 'Fixed Resource Personnel Cost', Comment = 'ESP="Coste fijo de personal"';
            DecimalPlaces = 2 : 2;
            Editable = false;
            ToolTip = 'Shows accounting expenses linked to fixed resources during the calculation period, less the configured annual deductions in full, with a minimum of zero.', Comment = 'ESP="Muestra los gastos contables vinculados a recursos fijos durante el periodo del cálculo, menos los descuentos anuales configurados íntegros, con un mínimo de cero."';
        }
        field(37; "JMC Industry Resource Pct."; Decimal)
        {
            Caption = 'Industry Personnel Cost %', Comment = 'ESP="% personal Alimentación"';
            DecimalPlaces = 0 : 2;
            MinValue = 0;
            MaxValue = 100;
            Editable = false;
            ToolTip = 'Shows the Industry structure percentage used to allocate fixed personnel cost.', Comment = 'ESP="Muestra el porcentaje de estructura de Alimentación utilizado para repartir el coste fijo de personal."';
        }
        field(38; "JMC Catering Resource Pct."; Decimal)
        {
            Caption = 'Catering Personnel Cost %', Comment = 'ESP="% personal Catering"';
            DecimalPlaces = 0 : 2;
            MinValue = 0;
            MaxValue = 100;
            Editable = false;
            ToolTip = 'Shows the Catering structure percentage used to allocate fixed personnel cost.', Comment = 'ESP="Muestra el porcentaje de estructura de Catering utilizado para repartir el coste fijo de personal."';
        }
        field(39; "JMC Industry Resource Allocation"; Decimal)
        {
            Caption = 'Industry Personnel Cost', Comment = 'ESP="Coste personal Alimentación"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(40; "JMC Catering Resource Allocation"; Decimal)
        {
            Caption = 'Catering Personnel Cost', Comment = 'ESP="Coste personal Catering"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(41; "JMC Resource Cost Pending"; Decimal)
        {
            Caption = 'Unallocated Personnel Cost', Comment = 'ESP="Coste de personal pendiente de reparto"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(42; "JMC Catering Direct Personnel"; Decimal)
        {
            Caption = 'Catering Direct Personnel Cost', Comment = 'ESP="Coste directo de personal Catering"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(43; "JMC Industry Direct Personnel"; Decimal)
        {
            Caption = 'Industry Direct Personnel Cost', Comment = 'ESP="Coste directo de personal Alimentación"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(44; "JMC Personnel Sources Ready"; Boolean)
        {
            Caption = 'Personnel Sources Ready', Comment = 'ESP="Orígenes de personal preparados"';
            Editable = false;
        }
        field(45; "JMC Manual Catering Pct."; Decimal)
        {
            Caption = 'Manual Catering Structure %', Comment = 'ESP="% estructura Catering manual"';
            MinValue = 0;
            MaxValue = 100;
        }
        field(46; "JMC Manual Industry Pct."; Decimal)
        {
            Caption = 'Manual Industry Structure %', Comment = 'ESP="% estructura Alimentación manual"';
            MinValue = 0;
            MaxValue = 100;
        }
        field(47; "JMC Has Manual Catering Pct."; Boolean)
        {
            Caption = 'Manual Catering % Entered', Comment = 'ESP="% Catering manual informado"';
        }
        field(48; "JMC Has Manual Industry Pct."; Boolean)
        {
            Caption = 'Manual Industry % Entered', Comment = 'ESP="% Alimentación manual informado"';
        }
        field(49; "JMC Variable Payroll Cost"; Decimal)
        {
            Caption = 'Variable Personnel Payroll Cost', Comment = 'ESP="Coste de nóminas personal variable"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(50; "JMC Payroll Comparison Ready"; Boolean)
        {
            Caption = 'Payroll Comparison Available', Comment = 'ESP="Comparación de nóminas disponible"';
            Editable = false;
        }
        field(51; "JMC Fixed Personnel Gross"; Decimal)
        {
            Caption = 'Fixed Personnel Before Deductions', Comment = 'ESP="Personal fijo antes de descuentos"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(52; "JMC Personnel Breakdown Ready"; Boolean)
        {
            Caption = 'Personnel Breakdown Available', Comment = 'ESP="Desglose de personal disponible"';
            Editable = false;
        }
        field(53; "JMC Variable Payroll G_L"; Decimal)
        {
            Caption = 'Variable Personnel Accounting Cost', Comment = 'ESP="Personal variable: contabilidad"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(54; "JMC Variable Payroll History"; Decimal)
        {
            Caption = 'Variable Personnel Payroll History', Comment = 'ESP="Personal variable: histórico de nóminas"';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(55; "JMC Unapplied Payroll Cost"; Decimal)
        {
            Caption = 'Unapplied Payroll Expense', Comment = 'ESP="Gasto de nóminas no aplicada"';
            ToolTip = 'Shows the positive difference between variable payroll and total direct personnel cost included in industrial structure. A negative difference contributes zero.', Comment = 'ESP="Muestra la diferencia positiva entre nóminas variables y coste directo total de personal incluida en la estructura industrial. Una diferencia negativa aporta cero."';
            DecimalPlaces = 2 : 2;
            Editable = false;
        }
        field(56; "JMC Payroll Allocation Ready"; Boolean)
        {
            Caption = 'Payroll Structure Allocation Ready', Comment = 'ESP="Reparto de nóminas en estructura preparado"';
            Editable = false;
        }
    }

    keys
    {
        key(PK; "JMC Code")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    var
        jmcExistingCostModel: Record "JMC Cost Model";
        jmcSingleModelErr: Label 'Only one cost model is allowed per company.', Comment = 'ESP="Solo se permite un modelo de costes por empresa."';
    begin
        TestField("JMC Code", 'GENERAL');
        jmcExistingCostModel.LockTable();
        if not jmcExistingCostModel.IsEmpty() then
            Error(jmcSingleModelErr);
        RecalculateAllocations();
    end;

    trigger OnDelete()
    var
        jmcCostModelLine: Record "JMC Cost Model Line";
        jmcDeduction: Record "JMC Personnel Deduction";
        jmcDetail: Codeunit "JMC Cost Calculation Detail";
    begin
        jmcCostModelLine.SetRange("JMC Model Code", "JMC Code");
        jmcCostModelLine.DeleteAll(true);
        jmcDeduction.SetRange("JMC Model Code", "JMC Code");
        jmcDeduction.DeleteAll(false);
        jmcDetail.DeleteSaved("JMC Code");
    end;

    trigger OnRename()
    var
        jmcCostModelLine: Record "JMC Cost Model Line";
        jmcDeduction: Record "JMC Personnel Deduction";
        jmcDetail: Record "JMC Cost Calculation Detail";
        jmcRenameWithLinesErr: Label 'You cannot rename a cost model that has lines.', Comment = 'ESP="No se puede cambiar el código de un modelo de costes que tiene líneas."';
        jmcRenameWithDetailErr: Label 'You cannot rename a cost model that has saved calculation detail.', Comment = 'ESP="No se puede cambiar el código de un modelo de costes que tiene detalle de cálculo guardado."';
        jmcRenameWithDeductionsErr: Label 'You cannot rename a cost model that has personnel deductions.', Comment = 'ESP="No se puede cambiar el código de un modelo de costes que tiene descuentos de personal."';
    begin
        TestField("JMC Code");
        jmcCostModelLine.SetRange("JMC Model Code", xRec."JMC Code");
        if not jmcCostModelLine.IsEmpty() then
            Error(jmcRenameWithLinesErr);
        jmcDetail.SetRange("JMC Model Code", xRec."JMC Code");
        if not jmcDetail.IsEmpty() then
            Error(jmcRenameWithDetailErr);
        jmcDeduction.SetRange("JMC Model Code", xRec."JMC Code");
        if not jmcDeduction.IsEmpty() then
            Error(jmcRenameWithDeductionsErr);
    end;

    procedure RecalculateAllocations()
    var
        jmcProductionCost: Decimal;
    begin
        if "JMC Catering Production Cost" < 0 then
            FieldError("JMC Catering Production Cost");
        if "JMC Industry Production Cost" < 0 then
            FieldError("JMC Industry Production Cost");
        jmcProductionCost := "JMC Catering Production Cost" + "JMC Industry Production Cost";
        if jmcProductionCost = 0 then begin
            "JMC Catering Structure Pct." := 0;
            "JMC Industry Structure Pct." := 0;
            "JMC Catering Allocation" := 0;
            "JMC Industry Allocation" := 0;
            "JMC Catering Resource Allocation" := 0;
            "JMC Industry Resource Allocation" := 0;
            "JMC Catering Resource Pct." := 0;
            "JMC Industry Resource Pct." := 0;
            exit;
        end;
        "JMC Catering Structure Pct." := "JMC Catering Production Cost" / jmcProductionCost * 100;
        "JMC Industry Structure Pct." := 100 - "JMC Catering Structure Pct.";
        if HasValidManualPercentages() then begin
            "JMC Catering Resource Pct." := "JMC Manual Catering Pct.";
            "JMC Industry Resource Pct." := "JMC Manual Industry Pct.";
        end else begin
            "JMC Catering Resource Pct." := "JMC Catering Structure Pct.";
            "JMC Industry Resource Pct." := "JMC Industry Structure Pct.";
        end;
        UpdateStructureAllocations();
    end;

    procedure SetResourceCostPercentages(jmcIndustryPct: Decimal; jmcCateringPct: Decimal)
    var
        jmcInvalidPctErr: Label 'Personnel percentages are calculated from structure percentages and cannot be changed manually.', Comment = 'ESP="Los porcentajes de personal se calculan a partir de los porcentajes de estructura y no pueden cambiarse manualmente."';
    begin
        if (jmcIndustryPct <> "JMC Industry Structure Pct.") or
           (jmcCateringPct <> "JMC Catering Structure Pct.")
        then
            Error(jmcInvalidPctErr);
        if ("JMC Industry Resource Pct." = jmcIndustryPct) and
           ("JMC Catering Resource Pct." = jmcCateringPct)
        then
            exit;
        Validate("JMC Industry Resource Pct.", jmcIndustryPct);
        Validate("JMC Catering Resource Pct.", jmcCateringPct);
        "JMC Calculation Current" := false;
        Modify(true);
    end;

    procedure SetManualPercentage(jmcCatering: Boolean; jmcText: Text)
    var
        jmcPercentage: Decimal;
        jmcHasPercentage: Boolean;
        jmcInvalidPctErr: Label 'Enter a percentage between 0 and 100, or leave the field empty.', Comment = 'ESP="Introduzca un porcentaje entre 0 y 100 o deje el campo vacío."';
    begin
        jmcText := DelChr(jmcText, '<>', ' ');
        jmcHasPercentage := jmcText <> '';
        if jmcHasPercentage then begin
            if not Evaluate(jmcPercentage, jmcText) then
                Error(jmcInvalidPctErr);
            if (jmcPercentage < 0) or (jmcPercentage > 100) then
                Error(jmcInvalidPctErr);
        end;
        if jmcCatering then begin
            if ("JMC Has Manual Catering Pct." = jmcHasPercentage) and ("JMC Manual Catering Pct." = jmcPercentage) then
                exit;
            "JMC Has Manual Catering Pct." := jmcHasPercentage;
            "JMC Manual Catering Pct." := jmcPercentage;
        end else begin
            if ("JMC Has Manual Industry Pct." = jmcHasPercentage) and ("JMC Manual Industry Pct." = jmcPercentage) then
                exit;
            "JMC Has Manual Industry Pct." := jmcHasPercentage;
            "JMC Manual Industry Pct." := jmcPercentage;
        end;
        "JMC Calculation Current" := false;
        Modify(true);
    end;

    procedure ApplyAllocationPercentages()
    var
        jmcManualPairErr: Label 'Enter both manual structure percentages, or leave both empty.', Comment = 'ESP="Introduzca ambos porcentajes de estructura manuales o deje ambos vacíos."';
        jmcManualSumErr: Label 'The manual structure percentages must add up to 100.', Comment = 'ESP="Los porcentajes de estructura manuales deben sumar 100."';
    begin
        if "JMC Has Manual Catering Pct." <> "JMC Has Manual Industry Pct." then
            Error(jmcManualPairErr);
        if "JMC Has Manual Catering Pct." then begin
            if not HasValidManualPercentages() then
                Error(jmcManualSumErr);
            "JMC Catering Resource Pct." := "JMC Manual Catering Pct.";
            "JMC Industry Resource Pct." := "JMC Manual Industry Pct.";
        end else begin
            "JMC Catering Resource Pct." := "JMC Catering Structure Pct.";
            "JMC Industry Resource Pct." := "JMC Industry Structure Pct.";
        end;
        UpdateStructureAllocations();
    end;

    local procedure HasValidManualPercentages(): Boolean
    begin
        exit("JMC Has Manual Catering Pct." and "JMC Has Manual Industry Pct." and
            ("JMC Manual Catering Pct." >= 0) and ("JMC Manual Catering Pct." <= 100) and
            ("JMC Manual Industry Pct." >= 0) and ("JMC Manual Industry Pct." <= 100) and
            ("JMC Manual Catering Pct." + "JMC Manual Industry Pct." = 100));
    end;

    local procedure UpdateStructureAllocations()
    var
        jmcFixedCatering: Decimal;
        jmcNonPersonnel: Decimal;
    begin
        jmcFixedCatering := Round("JMC Fixed Resource Cost" * "JMC Catering Resource Pct." / 100, 0.01);
        "JMC Catering Resource Allocation" := jmcFixedCatering;
        "JMC Industry Resource Allocation" := "JMC Fixed Resource Cost" - jmcFixedCatering;
        jmcNonPersonnel := "JMC Total Structure Cost" - "JMC Fixed Resource Cost";
        "JMC Catering Allocation" := Round(jmcNonPersonnel * "JMC Catering Resource Pct." / 100, 0.01) +
            "JMC Catering Resource Allocation";
        "JMC Industry Allocation" := Round("JMC Total Structure Cost", 0.01) - "JMC Catering Allocation";
    end;
}
