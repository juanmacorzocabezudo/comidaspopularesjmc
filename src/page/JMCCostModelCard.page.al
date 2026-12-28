page 53109 "JMC Cost Model Card"
{
    Caption = 'Structure Calculation', Comment = 'ESP="Cálculo de estructura"';
    PageType = Card;
    SourceTable = "JMC Cost Model";
    ApplicationArea = All;
    UsageCategory = Administration;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(JMCPersonnelSummary)
            {
                Caption = 'Payroll Personnel Cost Summary', Comment = 'ESP="Resumen costes personal Nóminas"';
                Editable = false;

                field(JMCSummaryUnavailable; JMCPayrollUnavailableLbl)
                {
                    ApplicationArea = All;
                    Caption = 'Payroll Comparison', Comment = 'ESP="Comparación con nóminas"';
                    ToolTip = 'Calculate all costs to obtain the payroll comparison for the selected period.', Comment = 'ESP="Calcule todos los costes para obtener la comparación con nóminas del periodo seleccionado."';
                    Visible = JMCComparisonUnavailable;
                }
                group(JMCSummaryAmounts)
                {
                    ShowCaption = false;
                    Visible = JMCPayrollComparisonReady;

                    field(JMCSummaryPersonnel; Rec."JMC Variable Payroll Cost" + Rec."JMC Fixed Resource Cost")
                    {
                        ApplicationArea = All;
                        Caption = 'Total Personnel Cost', Comment = 'ESP="Total coste personal"';
                        ToolTip = 'Shows variable payroll expenses plus fixed personnel expenses after deductions. This accounting comparison is not the personnel cost allocated to activities.', Comment = 'ESP="Muestra los gastos de nóminas variables más los gastos de personal fijo tras descuentos. Esta comparación contable no es el coste de personal repartido entre actividades."';
                        DecimalPlaces = 2 : 2;
                        Importance = Promoted;
                        Style = Strong;
                        StyleExpr = true;
                    }
                    field(JMCSummaryVariable; Rec."JMC Variable Payroll Cost")
                    {
                        ApplicationArea = All;
                        Caption = 'Total Variable Personnel Cost', Comment = 'ESP="Total coste personal variable"';
                        ToolTip = 'Shows variable person resource expenses from accounting and payroll history. Other qualifying accounting expenses may also be included.', Comment = 'ESP="Muestra los gastos de recursos persona variables de contabilidad y del histórico de nóminas. Puede incluir otros gastos contables que cumplan los filtros."';
                        Importance = Promoted;
                        Style = Strong;
                        StyleExpr = true;
                    }
                }
                field(JMCSummaryFixed; Rec."JMC Fixed Resource Cost")
                {
                    ApplicationArea = All;
                    Caption = 'Total Fixed Personnel Cost', Comment = 'ESP="Total coste personal fijo"';
                    ToolTip = 'Shows fixed personnel expenses after the configured deductions.', Comment = 'ESP="Muestra los gastos de personal fijo después de los descuentos configurados."';
                    Importance = Promoted;
                    Style = Strong;
                    StyleExpr = true;
                }
            }
            group(JMCProductionBasis)
            {
                Caption = 'Allocation Basis: Production Costs', Comment = 'ESP="Base de reparto: costes de producción"';

                group(JMCAssemblyExpenses)
                {
                    Caption = 'Production Expenses', Comment = 'ESP="Gastos de producción"';

                    field("JMC Total Production Cost"; Rec."JMC Catering Production Cost" + Rec."JMC Industry Production Cost")
                    {
                        ApplicationArea = All;
                        Caption = 'Total Production Cost', Comment = 'ESP="Coste de producción total"';
                        ToolTip = 'Shows the sum of Catering and Industry production costs.', Comment = 'ESP="Muestra la suma de los costes de producción de Catering y Alimentación."';
                        DecimalPlaces = 2 : 2;
                        Editable = false;
                        Importance = Promoted;
                        Style = Strong;
                        StyleExpr = true;
                    }
                    field("JMC Catering Production Cost"; Rec."JMC Catering Production Cost")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Shows Catering production including direct personnel and machine costs from assemblies and eligible events. Direct personnel is also shown separately for analysis and must not be added again.', Comment = 'ESP="Muestra la producción de Catering incluidos el personal directo y las máquinas de ensamblados y eventos válidos. El personal directo se muestra también por separado para su análisis y no debe sumarse de nuevo."';
                        DrillDown = true;

                        trigger OnDrillDown()
                        begin
                            ShowSummaryDetail(Rec.FieldNo("JMC Catering Production Cost"));
                        end;
                    }
                    field("JMC Industry Production Cost"; Rec."JMC Industry Production Cost")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Shows Alimentacion production including direct personnel and machine costs from selected posted assemblies. Direct personnel is also shown separately for analysis and must not be added again.', Comment = 'ESP="Muestra la producción de Alimentación incluidos el personal directo y las máquinas de los ensamblados registrados seleccionados. El personal directo se muestra también por separado para su análisis y no debe sumarse de nuevo."';
                        DrillDown = true;

                        trigger OnDrillDown()
                        begin
                            ShowSummaryDetail(Rec.FieldNo("JMC Industry Production Cost"));
                        end;
                    }
                }
                group(JMCStructureAnalysis)
                {
                    Caption = 'Total Structure Analysis', Comment = 'ESP="Análisis Estructura total"';

                    group(JMCStructureComparison)
                    {
                        ShowCaption = false;
                        Visible = JMCPayrollComparisonReady;

                        field(JMCStructureTotalComparison; Rec."JMC Total Structure Cost")
                        {
                            ApplicationArea = All;
                            Caption = 'Total Structure Expense', Comment = 'ESP="Gasto de estructura TOTAL"';
                            ToolTip = 'Shows configured accounting and Cronus structure expenses excluding people, plus fixed personnel and positive unapplied variable payroll. Direct personnel is not added. Select it to see the saved breakdown.', Comment = 'ESP="Muestra los gastos de estructura configurados de contabilidad y Cronus excluyendo personas, más el personal fijo y las nóminas variables positivas no aplicadas. No se añade el personal directo. Púlselo para ver el desglose guardado."';
                            DecimalPlaces = 2 : 2;
                            Editable = false;
                            Style = Strong;
                            StyleExpr = true;
                            DrillDown = true;

                            trigger OnDrillDown()
                            begin
                                ShowSummaryDetail(Rec.FieldNo("JMC Total Structure Cost"));
                            end;
                        }
                    }
                    field(JMCStructurePL; Rec."JMC Fixed Industrial Fund" + Rec."JMC Fixed Management Fund" - Rec."JMC Unapplied Payroll Cost")
                    {
                        ApplicationArea = All;
                        Caption = 'P&L Structure Expense', Comment = 'ESP="Gasto de estructura PYG"';
                        ToolTip = 'Shows the saved structure expense before the unapplied payroll amount. It includes eligible industrial and management accounting and Cronus expenses.', Comment = 'ESP="Muestra el gasto de estructura guardado antes de añadir las nóminas no aplicadas. Incluye los gastos industriales y de gestión aptos de contabilidad y Cronus."';
                        DecimalPlaces = 2 : 2;
                        Editable = false;
                    }
                    field(JMCStructurePersonnel; Rec."JMC Fixed Resource Cost")
                    {
                        Caption = 'Personnel Included in Structure', Comment = 'ESP="Personal incluido en estructura"';
                        ToolTip = 'Shows fixed personnel after deductions, included once in total structure and the CA/PT allocations. Direct assembly and event personnel is excluded.', Comment = 'ESP="Muestra el personal fijo tras descuentos, incluido una sola vez en el total de estructura y los repartos CA/PT. Se excluye el personal directo de ensamblados y eventos."';
                        ApplicationArea = All;
                        DecimalPlaces = 2 : 2;
                        Editable = false;
                    }
                    group(JMCUnappliedPayrollComparison)
                    {
                        ShowCaption = false;
                        Visible = JMCPayrollAllocationAvailable;

                        field(JMCUnappliedPayroll; Rec."JMC Unapplied Payroll Cost")
                        {
                            ApplicationArea = All;
                            Caption = 'Unapplied Payroll Expense', Comment = 'ESP="Gasto de nóminas no aplicada"';
                            ToolTip = 'Shows the positive difference between variable payroll and total direct personnel included in industrial structure. A negative difference contributes zero. Direct personnel includes people of any cost type.', Comment = 'ESP="Muestra la diferencia positiva entre nóminas variables y personal directo total incluida en la estructura industrial. Una diferencia negativa aporta cero. El personal directo incluye personas de cualquier tipo de coste."';
                            DecimalPlaces = 2 : 2;
                            Editable = false;
                            DrillDown = true;

                            trigger OnDrillDown()
                            begin
                                ShowSummaryDetail(Rec.FieldNo("JMC Unapplied Payroll Cost"));
                            end;
                        }
                    }
                    field(JMCPayrollAllocationWarning; JMCPayrollAllocationWarningLbl)
                    {
                        ApplicationArea = All;
                        Caption = 'Calculation Update', Comment = 'ESP="Actualización del cálculo"';
                        ToolTip = 'Calculate all costs again to apply the current structure and payroll account exclusion rules.', Comment = 'ESP="Calcule todos los costes de nuevo para aplicar las reglas actuales de estructura y exclusión de cuentas de nóminas."';
                        Visible = JMCPayrollAllocationOutdated;
                        MultiLine = true;
                        Editable = false;
                    }
                }
                group(JMCStructureAllocation)
                {
                    Caption = 'Structure Allocation', Comment = 'ESP="Reparto de Estructura"';

                    field("JMC Catering Allocation"; Rec."JMC Catering Allocation")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Shows Catering industrial and management structure plus fixed personnel, without adding direct costs. Product totals and the CA application check use this same allocation.', Comment = 'ESP="Muestra la estructura industrial y de gestión de Catering más el personal fijo, sin añadir costes directos. Los totales de producto y el control al aplicar CA utilizan este mismo reparto."';
                        DrillDown = true;

                        trigger OnDrillDown()
                        begin
                            ShowSummaryDetail(Rec.FieldNo("JMC Catering Allocation"));
                        end;
                    }
                    field("JMC Industry Allocation"; Rec."JMC Industry Allocation")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Shows Industry industrial and management structure plus fixed personnel, without adding direct costs. Product totals and the PT application check use this same allocation.', Comment = 'ESP="Muestra la estructura industrial y de gestión de Alimentación más el personal fijo, sin añadir costes directos. Los totales de producto y el control al aplicar PT utilizan este mismo reparto."';
                        DrillDown = true;

                        trigger OnDrillDown()
                        begin
                            ShowSummaryDetail(Rec.FieldNo("JMC Industry Allocation"));
                        end;
                    }
                    group(JMCCalculatedPercentages)
                    {
                        Caption = 'Calculated Structure Percentages', Comment = 'ESP="Porcentajes de estructura calculados"';

                        field("JMC Catering Structure Pct."; Rec."JMC Catering Structure Pct.")
                        {
                            ApplicationArea = All;
                            ToolTip = 'Shows the Catering share of total production costs, which already include direct personnel. Fixed personnel is allocated afterwards.', Comment = 'ESP="Muestra la proporción de Catering sobre los costes totales de producción, que ya incluyen el personal directo. El personal fijo se reparte después."';
                            DrillDown = true;

                            trigger OnDrillDown()
                            begin
                                ShowSummaryDetail(Rec.FieldNo("JMC Catering Structure Pct."));
                            end;
                        }
                        field("JMC Industry Structure Pct."; Rec."JMC Industry Structure Pct.")
                        {
                            ApplicationArea = All;
                            ToolTip = 'Shows the Alimentacion share of total production costs, which already include direct personnel. It is the percentage remaining after Catering.', Comment = 'ESP="Muestra la proporción de Alimentación sobre los costes totales de producción, que ya incluyen el personal directo. Es el porcentaje restante después de Catering."';
                            DrillDown = true;

                            trigger OnDrillDown()
                            begin
                                ShowSummaryDetail(Rec.FieldNo("JMC Industry Structure Pct."));
                            end;
                        }
                    }
                    group(JMCManualPercentages)
                    {
                        Caption = 'Manual Structure Percentages', Comment = 'ESP="Porcentajes de estructura manuales"';

                        field(JMCManualCateringPct; JMCManualCateringPct)
                        {
                            Caption = 'Manual Catering Structure %', Comment = 'ESP="% estructura Catering manual"';
                            ToolTip = 'Enter a manual percentage or leave it empty. Recalculate costs to apply both manual percentages.', Comment = 'ESP="Introduzca un porcentaje manual o déjelo vacío. Recalcule los costes para aplicar ambos porcentajes manuales."';
                            ApplicationArea = All;

                            trigger OnValidate()
                            begin
                                Rec.SetManualPercentage(true, JMCManualCateringPct);
                                LoadManualPercentages();
                            end;
                        }
                        field(JMCManualIndustryPct; JMCManualIndustryPct)
                        {
                            Caption = 'Manual Industry Structure %', Comment = 'ESP="% estructura Alimentación manual"';
                            ToolTip = 'Enter a manual percentage or leave it empty. Recalculate costs to apply both manual percentages.', Comment = 'ESP="Introduzca un porcentaje manual o déjelo vacío. Recalcule los costes para aplicar ambos porcentajes manuales."';
                            ApplicationArea = All;

                            trigger OnValidate()
                            begin
                                Rec.SetManualPercentage(false, JMCManualIndustryPct);
                                LoadManualPercentages();
                            end;
                        }
                    }
                }
            }
            group(JMCVariablePersonnelTab)
            {
                Caption = 'Variable Personnel Costs', Comment = 'ESP="Costes variables de personal"';
                Editable = false;

                group(JMCVariableComparison)
                {
                    Caption = 'Variable Payroll Comparison', Comment = 'ESP="Comparación de nóminas variables"';

                    field(JMCComparisonUnavailable; JMCPayrollUnavailableLbl)
                    {
                        Caption = 'Payroll Comparison', Comment = 'ESP="Comparación con nóminas"';
                        ToolTip = 'Calculate all costs to obtain the payroll comparison for the selected period.', Comment = 'ESP="Calcule todos los costes para obtener la comparación con nóminas del periodo seleccionado."';
                        ApplicationArea = All;
                        Visible = JMCComparisonUnavailable;
                    }
                    group(JMCPayrollComparisonAmounts)
                    {
                        ShowCaption = false;
                        Visible = JMCPayrollComparisonReady;

                        field("JMC Variable Payroll Cost"; Rec."JMC Variable Payroll Cost")
                        {
                            ApplicationArea = All;
                            ToolTip = 'Shows signed G/L and payroll history amounts for variable person resources, using the saved period and account filter. Other qualifying accounting expenses may also be included.', Comment = 'ESP="Muestra los importes con signo de contabilidad y del histórico de nóminas de recursos persona variables, con el periodo y filtro de cuentas guardados. Puede incluir otros gastos contables que cumplan esos filtros."';
                            Importance = Promoted;
                        }
                        field(JMCTotalDirectPersonnel; Rec."JMC Catering Direct Personnel" + Rec."JMC Industry Direct Personnel")
                        {
                            Caption = 'Assembly Personnel Cost', Comment = 'ESP="Coste de personal ensamblados"';
                            ToolTip = 'Shows the total direct personnel cost from selected assemblies and eligible events, including people of any cost type.', Comment = 'ESP="Muestra el coste directo total de personal de los ensamblados seleccionados y eventos válidos, incluidas las personas de cualquier tipo de coste."';
                            ApplicationArea = All;
                            DecimalPlaces = 2 : 2;
                        }
                        field(JMCPayrollDifference; Rec."JMC Variable Payroll Cost" - Rec."JMC Catering Direct Personnel" - Rec."JMC Industry Direct Personnel")
                        {
                            Caption = 'Payroll and Direct Cost Difference', Comment = 'ESP="Diferencia entre nóminas y coste directo"';
                            ToolTip = 'Shows variable personnel payroll cost minus total direct personnel cost. The amounts cover different resource cost types and sources, so a difference does not necessarily mean an error.', Comment = 'ESP="Muestra el coste de nóminas de personal variable menos el coste directo total. Los importes incluyen distintos tipos de coste y orígenes, por lo que una diferencia no implica necesariamente un error."';
                            ApplicationArea = All;
                            DecimalPlaces = 2 : 2;
                        }
                    }
                }
                group(JMCDirectPersonnel)
                {
                    Caption = 'Direct Personnel Cost', Comment = 'ESP="Coste directo de personal"';

                    field("JMC Catering Direct Personnel"; Rec."JMC Catering Direct Personnel")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Shows person resource costs from selected posted assemblies whose parent item starts with CA and from eligible event assignments, regardless of resource cost type.', Comment = 'ESP="Muestra los costes de recursos de tipo persona de los ensamblados registrados seleccionados cuyo producto principal empieza por CA y de las asignaciones a eventos válidos, con independencia del tipo de coste del recurso."';
                        DrillDown = true;

                        trigger OnDrillDown()
                        begin
                            ShowSummaryDetail(Rec.FieldNo("JMC Catering Direct Personnel"));
                        end;
                    }
                    field("JMC Industry Direct Personnel"; Rec."JMC Industry Direct Personnel")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Shows person resource costs from selected posted assemblies whose parent item starts with PT, regardless of resource cost type.', Comment = 'ESP="Muestra los costes de recursos de tipo persona de los ensamblados registrados seleccionados cuyo producto principal empieza por PT, con independencia del tipo de coste del recurso."';
                        DrillDown = true;

                        trigger OnDrillDown()
                        begin
                            ShowSummaryDetail(Rec.FieldNo("JMC Industry Direct Personnel"));
                        end;
                    }
                }
            }
            group(JMCFixedPersonnelTab)
            {
                Caption = 'Fixed Personnel Costs', Comment = 'ESP="Costes fijos de personal"';
                Editable = false;

                group(JMCFixedPersonnel)
                {
                    Caption = 'Applied Personnel Percentages', Comment = 'ESP="Porcentajes de personal aplicados"';
                    Editable = false;

                    field("JMC Catering Resource Pct."; Rec."JMC Catering Resource Pct.")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Shows the Catering structure percentage used for fixed personnel cost.', Comment = 'ESP="Muestra el porcentaje de estructura de Catering utilizado para el coste fijo de personal."';
                    }
                    field("JMC Industry Resource Pct."; Rec."JMC Industry Resource Pct.")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Shows the Industry structure percentage used for fixed personnel cost.', Comment = 'ESP="Muestra el porcentaje de estructura de Alimentación utilizado para el coste fijo de personal."';
                    }
                }
                group(JMCFixedPersonnelAllocation)
                {
                    Caption = 'Fixed Personnel Cost Allocation', Comment = 'ESP="Reparto coste fijo personal"';
                    Editable = false;

                    field(JMCCateringFixedPersonnel; JMCCateringFixedPersonnelCost)
                    {
                        Caption = 'Catering Personnel Cost', Comment = 'ESP="Coste personal Catering"';
                        ToolTip = 'Shows the Catering share of fixed personnel cost, excluding direct personnel cost. Select the amount to see its calculation and fixed personnel sources.', Comment = 'ESP="Muestra la parte de Catering del coste de personal fijo, sin el coste directo. Pulse el importe para ver su cálculo y los orígenes del personal fijo."';
                        ApplicationArea = All;
                        DecimalPlaces = 2 : 2;
                        DrillDown = true;

                        trigger OnDrillDown()
                        begin
                            ShowFixedPersonnelDetail(Rec.FieldNo("JMC Catering Resource Allocation"));
                        end;
                    }
                    field(JMCIndustryFixedPersonnel; JMCIndustryFixedPersonnelCost)
                    {
                        Caption = 'Industry Personnel Cost', Comment = 'ESP="Coste personal Alimentación"';
                        ToolTip = 'Shows the Industry share of fixed personnel cost, excluding direct personnel cost. Select the amount to see its calculation and fixed personnel sources.', Comment = 'ESP="Muestra la parte de Alimentación del coste de personal fijo, sin el coste directo. Pulse el importe para ver su cálculo y los orígenes del personal fijo."';
                        ApplicationArea = All;
                        DecimalPlaces = 2 : 2;
                        DrillDown = true;

                        trigger OnDrillDown()
                        begin
                            ShowFixedPersonnelDetail(Rec.FieldNo("JMC Industry Resource Allocation"));
                        end;
                    }
                }
                group(JMCFixedPersonnelCosts)
                {
                    Caption = 'Fixed Personnel Cost', Comment = 'ESP="Coste de personal fijo"';

                    field(JMCFixedBreakdownUnavailable; JMCFixedBreakdownUnavailableLbl)
                    {
                        Caption = 'Fixed Personnel Breakdown', Comment = 'ESP="Desglose de personal fijo"';
                        ToolTip = 'Calculate all costs to see the saved fixed personnel cost before deductions and the applied deductions.', Comment = 'ESP="Calcule todos los costes para ver el coste de personal fijo guardado antes de descuentos y los descuentos aplicados."';
                        ApplicationArea = All;
                        Visible = JMCFixedBreakdownUnavailable;
                    }
                    group(JMCFixedBreakdown)
                    {
                        ShowCaption = false;
                        Visible = JMCPersonnelBreakdownReady;

                        field("JMC Fixed Personnel Gross"; Rec."JMC Fixed Personnel Gross")
                        {
                            ApplicationArea = All;
                            ToolTip = 'Shows the fixed personnel cost before annual deductions in the saved calculation.', Comment = 'ESP="Muestra el coste de personal fijo antes de descuentos anuales en el cálculo guardado."';
                        }
                        field(JMCFixedAppliedDeductions; Rec."JMC Fixed Personnel Gross" - Rec."JMC Fixed Resource Cost")
                        {
                            Caption = 'Applied Deductions', Comment = 'ESP="Descuentos aplicados"';
                            ToolTip = 'Shows deductions applied to fixed personnel cost, limited to the available cost. This is the difference between the saved cost before deductions and the final cost.', Comment = 'ESP="Muestra los descuentos aplicados al coste fijo de personal, limitados al coste disponible. Es la diferencia entre el coste guardado antes de descuentos y el coste final."';
                            ApplicationArea = All;
                            DecimalPlaces = 2 : 2;
                        }
                    }
                    field("JMC Fixed Resource Cost"; Rec."JMC Fixed Resource Cost")
                    {
                        Caption = 'Total Fixed Personnel Cost', Comment = 'ESP="Total coste fijo personal"';
                        ApplicationArea = All;
                        ToolTip = 'Shows accounting expenses associated with fixed resources, excluding closing entries and balance sheet accounts, less the configured annual deductions in full, with a minimum of zero. Select the amount to review its sources.', Comment = 'ESP="Muestra los gastos contables asociados a recursos fijos, sin movimientos de cierre ni cuentas de balance, menos los descuentos anuales configurados íntegros, con un mínimo de cero. Pulse el importe para consultar sus orígenes."';
                        DrillDown = true;
                        Importance = Promoted;
                        Style = Strong;
                        StyleExpr = true;

                        trigger OnDrillDown()
                        begin
                            ShowSummaryDetail(Rec.FieldNo("JMC Fixed Resource Cost"));
                        end;
                    }
                }
            }
            group(JMCPersonnelResult)
            {
                Caption = 'Personnel Summary by Business Line', Comment = 'ESP="Resumen de personal por línea"';
                Editable = false;
                Visible = JMCPersonnelSourcesReady;

                group(JMCCateringResult)
                {
                    Caption = 'Catering', Comment = 'ESP="Catering"';

                    field(JMCCateringResultDirect; Rec."JMC Catering Direct Personnel")
                    {
                        ApplicationArea = All;
                        Caption = 'Direct Personnel', Comment = 'ESP="Personal directo"';
                        ToolTip = 'Shows the direct personnel cost included in Catering production.', Comment = 'ESP="Muestra el coste de personal directo incluido en la producción de Catering."';
                    }
                    field(JMCCateringResultFixed; JMCCateringFixedPersonnelCost)
                    {
                        ApplicationArea = All;
                        Caption = 'Fixed Personnel', Comment = 'ESP="Personal fijo"';
                        ToolTip = 'Shows the fixed personnel cost allocated to Catering.', Comment = 'ESP="Muestra el coste de personal fijo repartido a Catering."';
                        DecimalPlaces = 2 : 2;
                    }
                    field(JMCCateringResultTotal; JMCCateringFixedPersonnelCost + Rec."JMC Catering Direct Personnel")
                    {
                        ApplicationArea = All;
                        Caption = 'Total Personnel', Comment = 'ESP="Total personal"';
                        ToolTip = 'Shows direct plus fixed personnel for Catering for analysis. Only fixed personnel is allocated as personnel structure; direct personnel is not added to product costs.', Comment = 'ESP="Muestra el personal directo más el fijo de Catering para su análisis. Solo el fijo se reparte como estructura de personal; el directo no se añade a los costes de producto."';
                        Importance = Promoted;
                        Style = Strong;
                        StyleExpr = true;
                    }
                }
                group(JMCIndustryResult)
                {
                    Caption = 'Industry', Comment = 'ESP="Alimentación"';

                    field(JMCIndustryResultDirect; Rec."JMC Industry Direct Personnel")
                    {
                        ApplicationArea = All;
                        Caption = 'Direct Personnel', Comment = 'ESP="Personal directo"';
                        ToolTip = 'Shows the direct personnel cost included in Industry production.', Comment = 'ESP="Muestra el coste de personal directo incluido en la producción de Alimentación."';
                    }
                    field(JMCIndustryResultFixed; JMCIndustryFixedPersonnelCost)
                    {
                        ApplicationArea = All;
                        Caption = 'Fixed Personnel', Comment = 'ESP="Personal fijo"';
                        ToolTip = 'Shows the fixed personnel cost allocated to Industry.', Comment = 'ESP="Muestra el coste de personal fijo repartido a Alimentación."';
                        DecimalPlaces = 2 : 2;
                    }
                    field(JMCIndustryResultTotal; JMCIndustryFixedPersonnelCost + Rec."JMC Industry Direct Personnel")
                    {
                        ApplicationArea = All;
                        Caption = 'Total Personnel', Comment = 'ESP="Total personal"';
                        ToolTip = 'Shows direct plus fixed personnel for Industry for analysis. Only fixed personnel is allocated as personnel structure; direct personnel is not added to product costs.', Comment = 'ESP="Muestra el personal directo más el fijo de Alimentación para su análisis. Solo el fijo se reparte como estructura de personal; el directo no se añade a los costes de producto."';
                        Importance = Promoted;
                        Style = Strong;
                        StyleExpr = true;
                    }
                }
            }
            group(JMCCAProducts)
            {
                Caption = 'CA Products - Catering', Comment = 'ESP="Productos CA - Catering"';

                field(JMCCATarget; Rec."JMC Catering Allocation")
                {
                    Caption = 'Allocated Total', Comment = 'ESP="Total de reparto asignado"';
                    ToolTip = 'Shows the Catering structure allocation before unit cost rounding.', Comment = 'ESP="Muestra el reparto de estructura de Catering antes de redondear los costes unitarios."';
                    ApplicationArea = All;
                    Editable = false;
                }
                field(JMCCAProposed; JMCCAProposed)
                {
                    Caption = 'Proposed Total', Comment = 'ESP="Total propuesto"';
                    ToolTip = 'Shows final manual cost times actual production quantity for all eligible CA products, regardless of list filters.', Comment = 'ESP="Muestra el coste final manual por la cantidad real de fabricación de todos los productos CA aptos, sin depender de los filtros del listado."';
                    ApplicationArea = All;
                    DecimalPlaces = 2 : 2;
                    Editable = false;
                }
            }
            part(SalesLines; "JMC Cost Model Lines")
            {
                Caption = 'CA Products', Comment = 'ESP="Productos CA"';
                ApplicationArea = All;
                UpdatePropagation = Both;
                SubPageLink = "JMC Model Code" = field("JMC Code"), "JMC Allocation Method" = const(Sales),
                              "JMC Business Line" = const('CATERING'), "JMC Item No." = filter('CA*');
            }
            group(JMCPTProducts)
            {
                Caption = 'PT Products - Industry', Comment = 'ESP="Productos PT - Alimentación"';

                field(JMCPTTarget; Rec."JMC Industry Allocation")
                {
                    Caption = 'Allocated Total', Comment = 'ESP="Total de reparto asignado"';
                    ToolTip = 'Shows the Industry structure allocation before unit cost rounding.', Comment = 'ESP="Muestra el reparto de estructura de Alimentación antes de redondear los costes unitarios."';
                    ApplicationArea = All;
                    Editable = false;
                }
                field(JMCPTProposed; JMCPTProposed)
                {
                    Caption = 'Proposed Total', Comment = 'ESP="Total propuesto"';
                    ToolTip = 'Shows final manual cost times actual production quantity for all eligible PT products, regardless of list filters.', Comment = 'ESP="Muestra el coste final manual por la cantidad real de fabricación de todos los productos PT aptos, sin depender de los filtros del listado."';
                    ApplicationArea = All;
                    DecimalPlaces = 2 : 2;
                    Editable = false;
                }
            }
            part(PTLines; "JMC Cost Model Lines")
            {
                Caption = 'PT Products', Comment = 'ESP="Productos PT"';
                ApplicationArea = All;
                UpdatePropagation = Both;
                SubPageLink = "JMC Model Code" = field("JMC Code"), "JMC Allocation Method" = const(Sales),
                              "JMC Business Line" = const('ALIMENTACION'), "JMC Item No." = filter('PT*');
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(JMCC01CostHistory)
            {
                Caption = 'Structure Cost History', Comment = 'ESP="Histórico costes de estructura"';
                ToolTip = 'Shows the history of structure costs applied to products.', Comment = 'ESP="Muestra el histórico de costes de estructura aplicados a los productos."';
                ApplicationArea = All;
                Image = History;
                RunObject = page "JMC C01 Cost History";
            }
            action(CalculateAllCosts)
            {
                Caption = 'Calculate All Costs', Comment = 'ESP="Calcular todos los costes"';
                ToolTip = 'Calculates accounting costs and the allocation against products for review, replacing model results only. It does not apply costs outside the model.', Comment = 'ESP="Calcula los costes contables y el reparto contra productos para revisión, sustituyendo solo los resultados del modelo. No aplica costes fuera del modelo."';
                ApplicationArea = All;
                Image = Calculate;

                trigger OnAction()
                var
                    jmcCalculation: Report "JMC Calculate Model Costs";
                begin
                    CurrPage.SaveRecord();
                    // Finish page edits before opening a modal request page.
                    Commit();
                    jmcCalculation.SetModel(Rec);
                    jmcCalculation.RunModal();
                    Rec.Get(Rec."JMC Code");
                    LoadManualPercentages();
                    LoadPayrollComparisonVisibility();
                    CurrPage.Update(false);
                end;
            }
            action(JMCCreateMissingStructureCosts)
            {
                Caption = 'Create C01 in Recipes', Comment = 'ESP="Crear C01 en recetas"';
                ToolTip = 'Adds structure cost C01 as an amount of 1.00 to current recipes without C01 in this company, including blocked products but excluding PI items. Existing costs, recipe statuses and archived versions are not changed. Calculate all costs afterwards.', Comment = 'ESP="Añade el coste de estructura C01 por importe de 1,00 a las recetas actuales sin C01 de esta empresa, incluidos los productos bloqueados pero excluidos los PI. No cambia costes existentes, estados de recetas ni versiones archivadas. Calcule todos los costes después."';
                ApplicationArea = All;
                Image = Create;

                trigger OnAction()
                var
                    jmcStructureCosts: Codeunit "JMC Structure Recipe Costs";
                    jmcCreated: Integer;
                    jmcExisting: Integer;
                    jmcConfirmQst: Label 'Create structure cost C01 with an amount of 1.00 in current recipes without C01 in this company, including blocked products but excluding PI items? Existing costs, recipe statuses and archived versions will not change.', Comment = 'ESP="¿Crear el coste de estructura C01 con un importe de 1,00 en las recetas actuales sin C01 de esta empresa, incluidos los productos bloqueados pero excluidos los PI? No se cambiarán costes existentes, estados de recetas ni versiones archivadas."';
                    jmcCompletedMsg: Label 'C01 creation completed. Recipes updated: %1. Recipes already containing C01: %2. Calculate all costs again to refresh the model.', Comment = 'ESP="Creación de C01 finalizada. Recetas actualizadas: %1. Recetas que ya tenían C01: %2. Calcule todos los costes de nuevo para actualizar el modelo."';
                begin
                    if not Confirm(jmcConfirmQst, false) then
                        exit;
                    CurrPage.SaveRecord();
                    jmcStructureCosts.CreateMissingStructureCosts(jmcCreated, jmcExisting);
                    Message(jmcCompletedMsg, jmcCreated, jmcExisting);
                end;
            }
            action(ResourceCostDistribution)
            {
                Caption = 'Resource Cost Distribution', Comment = 'ESP="Distribución del coste de personal"';
                ToolTip = 'Shows the structure percentages used automatically to split fixed accounting personnel cost between Industry and Catering.', Comment = 'ESP="Muestra los porcentajes de estructura utilizados automáticamente para repartir el coste fijo contable de personal entre Alimentación y Catering."';
                ApplicationArea = All;
                Image = Setup;

                trigger OnAction()
                var
                    jmcDistributionPage: Page "JMC Resource Cost Distribution";
                begin
                    CurrPage.SaveRecord();
                    Rec.TestField("JMC Personnel Sources Ready");
                    jmcDistributionPage.SetPercentages(Rec."JMC Industry Resource Pct.", Rec."JMC Catering Resource Pct.");
                    jmcDistributionPage.RunModal();
                end;
            }
            action(JMCPersonnelDeductions)
            {
                Caption = 'Fixed Personnel Deductions', Comment = 'ESP="Descuentos de personal fijo"';
                ToolTip = 'Configure annual amounts deducted in full from this model''s fixed personnel cost. Calculate all costs after changes.', Comment = 'ESP="Configure importes anuales que se descuentan íntegramente del coste fijo de personal de este modelo. Calcule todos los costes después de modificarlos."';
                ApplicationArea = All;
                Image = Setup;

                trigger OnAction()
                var
                    jmcDeductions: Page "JMC Personnel Deductions";
                begin
                    CurrPage.SaveRecord();
                    jmcDeductions.SetModel(Rec."JMC Code");
                    jmcDeductions.RunModal();
                    Rec.Get(Rec."JMC Code");
                    CurrPage.Update(false);
                end;
            }
            action(SimulateStructureCost)
            {
                Caption = 'Simulate Structure Cost', Comment = 'ESP="Simular coste de estructura"';
                ToolTip = 'Simulates a product quantity using the saved calculation against products, without recalculating or changing model costs.', Comment = 'ESP="Simula una cantidad de producto con el cálculo contra productos guardado, sin recalcular ni cambiar los costes del modelo."';
                ApplicationArea = All;
                Image = Calculate;

                trigger OnAction()
                var
                    jmcSimulator: Page "JMC Cost Model Simulator";
                begin
                    CurrPage.SaveRecord();
                    Commit();
                    jmcSimulator.SetModel(Rec."JMC Code");
                    jmcSimulator.RunModal();
                end;
            }
        }
        area(Promoted)
        {
            actionref(JMCC01CostHistoryPromoted; JMCC01CostHistory) { }
            actionref(CalculateAllCostsPromoted; CalculateAllCosts)
            {
            }
            actionref(ResourceCostDistributionPromoted; ResourceCostDistribution)
            {
            }
            actionref(JMCPersonnelDeductionsPromoted; JMCPersonnelDeductions)
            {
            }
            actionref(SimulateStructureCostPromoted; SimulateStructureCost)
            {
            }
        }
    }

    local procedure ShowSummaryDetail(jmcFieldNo: Integer)
    var
        jmcDetail: Page "JMC Cost Calculation Detail";
    begin
        CurrPage.SaveRecord();
        Commit();
        jmcDetail.SetSummary(Rec."JMC Code", jmcFieldNo);
        jmcDetail.RunModal();
    end;

    trigger OnAfterGetRecord()
    begin
        LoadManualPercentages();
        LoadPayrollComparisonVisibility();
        LoadProductAllocationTotals();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        LoadManualPercentages();
        LoadProductAllocationTotals();
    end;

    local procedure LoadProductAllocationTotals()
    var
        jmcRecipeCosts: Codeunit "JMC Structure Recipe Costs";
        jmcTarget: Decimal;
    begin
        jmcRecipeCosts.GetBusinessAllocationTotals(Rec."JMC Code", Enum::"JMC Business Line Filter"::Catering, jmcTarget, JMCCAProposed);
        jmcRecipeCosts.GetBusinessAllocationTotals(Rec."JMC Code", Enum::"JMC Business Line Filter"::Industry, jmcTarget, JMCPTProposed);
    end;

    local procedure LoadPayrollComparisonVisibility()
    var
        jmcDetail: Codeunit "JMC Cost Calculation Detail";
    begin
        JMCPayrollComparisonReady := Rec."JMC Payroll Comparison Ready";
        JMCComparisonUnavailable := not JMCPayrollComparisonReady;
        JMCPersonnelBreakdownReady := Rec."JMC Personnel Breakdown Ready";
        JMCFixedBreakdownUnavailable := not JMCPersonnelBreakdownReady;
        JMCPersonnelSourcesReady := Rec."JMC Personnel Sources Ready";
        JMCStructureOnlyCalculation := jmcDetail.HasPersonnelStructureTotals(Rec."JMC Code");
        JMCCateringFixedPersonnelCost := Rec."JMC Catering Resource Allocation";
        JMCIndustryFixedPersonnelCost := Rec."JMC Industry Resource Allocation";
        if not JMCStructureOnlyCalculation then begin
            JMCCateringFixedPersonnelCost -= Rec."JMC Catering Direct Personnel";
            JMCIndustryFixedPersonnelCost -= Rec."JMC Industry Direct Personnel";
        end;
        JMCPayrollAllocationAvailable := JMCPayrollComparisonReady and Rec."JMC Payroll Allocation Ready";
        JMCPayrollAllocationOutdated := (Rec."JMC Calculated At" <> 0DT) and
            (not Rec."JMC Payroll Allocation Ready" or not JMCStructureOnlyCalculation or not jmcDetail.HasCentPrecision(Rec."JMC Code") or
             not jmcDetail.HasPayrollAccountExclusion(Rec."JMC Code"));
    end;

    local procedure LoadManualPercentages()
    begin
        Clear(JMCManualCateringPct);
        Clear(JMCManualIndustryPct);
        if Rec."JMC Has Manual Catering Pct." then
            JMCManualCateringPct := Format(Rec."JMC Manual Catering Pct.");
        if Rec."JMC Has Manual Industry Pct." then
            JMCManualIndustryPct := Format(Rec."JMC Manual Industry Pct.");
    end;

    local procedure ShowFixedPersonnelDetail(jmcFieldNo: Integer)
    var
        jmcDetail: Page "JMC Cost Calculation Detail";
    begin
        CurrPage.SaveRecord();
        Commit();
        jmcDetail.SetFixedPersonnelSummary(Rec."JMC Code", jmcFieldNo);
        jmcDetail.RunModal();
    end;

    trigger OnOpenPage()
    var
        jmcModelCode: Code[20];
        jmcMultipleModelsErr: Label 'Multiple cost models exist. Resolve them before opening the cost model; no data has been changed.', Comment = 'ESP="Existen varios modelos de costes. Resuélvalos antes de abrir el modelo; no se ha modificado ningún dato."';
    begin
        Rec.Reset();
        Rec.LockTable();
        if Rec.FindFirst() then begin
            jmcModelCode := Rec."JMC Code";
            if Rec.Next() <> 0 then
                Error(jmcMultipleModelsErr);
            Rec.Get(jmcModelCode);
        end else begin
            Rec.Init();
            Rec."JMC Code" := 'GENERAL';
            Rec.Insert(true);
        end;
        Rec.SetRange("JMC Code", Rec."JMC Code");
    end;

    var
        JMCCAProposed: Decimal;
        JMCCateringFixedPersonnelCost: Decimal;
        JMCIndustryFixedPersonnelCost: Decimal;
        JMCStructureOnlyCalculation: Boolean;
        JMCPTProposed: Decimal;
        JMCManualCateringPct: Text[50];
        JMCManualIndustryPct: Text[50];
        JMCPayrollComparisonReady: Boolean;
        JMCComparisonUnavailable: Boolean;
        JMCPersonnelBreakdownReady: Boolean;
        JMCPersonnelSourcesReady: Boolean;
        JMCFixedBreakdownUnavailable: Boolean;
        JMCPayrollAllocationAvailable: Boolean;
        JMCPayrollAllocationOutdated: Boolean;
        JMCPayrollAllocationWarningLbl: Label 'The saved calculation uses an earlier method. Calculate all costs again to apply the current structure and payroll account exclusion rules.', Comment = 'ESP="El cálculo guardado utiliza un método anterior. Calcule todos los costes de nuevo para aplicar las reglas actuales de estructura y exclusión de cuentas de nóminas."';
        JMCPayrollUnavailableLbl: Label 'Calculate all costs to see this comparison.', Comment = 'ESP="Calcule todos los costes para ver esta comparación."';
        JMCFixedBreakdownUnavailableLbl: Label 'Calculate all costs to see the fixed personnel breakdown.', Comment = 'ESP="Calcule todos los costes para ver el desglose de personal fijo."';
}
