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
                Caption = 'Personnel Cost Summary', Comment = 'ESP="Resumen de costes de personal"';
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

                    field(JMCSummaryVariable; Rec."JMC Variable Payroll Cost")
                    {
                        ApplicationArea = All;
                        Caption = 'Variable Personnel Payroll Cost', Comment = 'ESP="Coste de nóminas de personal variable"';
                        ToolTip = 'Shows variable person resource expenses from accounting and payroll history. Other qualifying accounting expenses may also be included.', Comment = 'ESP="Muestra los gastos de recursos persona variables de contabilidad y del histórico de nóminas. Puede incluir otros gastos contables que cumplan los filtros."';
                        Importance = Promoted;
                        Style = Strong;
                        StyleExpr = true;
                    }
                    field(JMCSummaryPersonnel; Rec."JMC Variable Payroll Cost" + Rec."JMC Fixed Resource Cost")
                    {
                        ApplicationArea = All;
                        Caption = 'Variable and Fixed Personnel Expenses', Comment = 'ESP="Gastos de personal variable y fijo"';
                        ToolTip = 'Shows variable payroll expenses plus fixed personnel expenses after deductions. This accounting comparison is not the personnel cost allocated to activities.', Comment = 'ESP="Muestra los gastos de nóminas variables más los gastos de personal fijo tras descuentos. Esta comparación contable no es el coste de personal repartido entre actividades."';
                        DecimalPlaces = 2 : 2;
                        Importance = Promoted;
                        Style = Strong;
                        StyleExpr = true;
                    }
                }
                field(JMCSummaryFixed; Rec."JMC Fixed Resource Cost")
                {
                    ApplicationArea = All;
                    Caption = 'Total Fixed Personnel Cost', Comment = 'ESP="Total coste fijo personal"';
                    ToolTip = 'Shows fixed personnel expenses after the configured deductions.', Comment = 'ESP="Muestra los gastos de personal fijo después de los descuentos configurados."';
                    Importance = Promoted;
                    Style = Strong;
                    StyleExpr = true;
                }
            }
            group(JMCProductionBasis)
            {
                Caption = 'Allocation Basis: Production Costs', Comment = 'ESP="Base de reparto: costes de producción"';

                group(StructureBasis)
                {
                    ShowCaption = false;

                    field("JMC Total Structure Cost"; Rec."JMC Total Structure Cost")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Shows the fixed industrial and management expenses included in the last calculation. Variable expenses and recipe cost are excluded. Select the amount to see its saved breakdown.', Comment = 'ESP="Muestra la suma de los gastos fijos industriales y de gestión incluidos en el último cálculo. No incluye gastos variables ni el coste de receta. Pulse el importe para ver su desglose guardado."';
                        DrillDown = true;

                        trigger OnDrillDown()
                        begin
                            ShowSummaryDetail(Rec.FieldNo("JMC Total Structure Cost"));
                        end;
                    }
                    group(JMCAssemblyExpenses)
                    {
                        Caption = 'Production Expenses', Comment = 'ESP="Gastos de producción"';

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
                    }
                }
                group(JMCStructureAllocation)
                {
                    Caption = 'Structure Allocation', Comment = 'ESP="Reparto de estructura"';

                    field("JMC Catering Allocation"; Rec."JMC Catering Allocation")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Shows the structure expenses assigned to Catering according to its share of production and direct personnel costs, distributed among eligible items according to their production cost bases.', Comment = 'ESP="Muestra los gastos de estructura asignados a Catering según su proporción de los costes de producción y personal directo, repartidos entre los productos aptos según sus bases de coste de producción."';
                        DrillDown = true;

                        trigger OnDrillDown()
                        begin
                            ShowSummaryDetail(Rec.FieldNo("JMC Catering Allocation"));
                        end;
                    }
                    field("JMC Industry Allocation"; Rec."JMC Industry Allocation")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Shows the structure expenses assigned to Alimentacion according to its share of production and direct personnel costs, distributed among eligible items according to their production cost bases.', Comment = 'ESP="Muestra los gastos de estructura asignados a Alimentación según su proporción de los costes de producción y personal directo, repartidos entre los productos aptos según sus bases de coste de producción."';
                        DrillDown = true;

                        trigger OnDrillDown()
                        begin
                            ShowSummaryDetail(Rec.FieldNo("JMC Industry Allocation"));
                        end;
                    }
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

                        group(JMCVariableSourceBreakdown)
                        {
                            ShowCaption = false;
                            Visible = JMCPersonnelBreakdownReady;

                            field("JMC Variable Payroll G_L"; Rec."JMC Variable Payroll G_L")
                            {
                                ApplicationArea = All;
                                ToolTip = 'Shows signed G/L expenses for variable person resources using the saved period and account filter. This can include expenses other than payroll.', Comment = 'ESP="Muestra los gastos contables con signo de recursos persona variables, con el periodo y filtro de cuentas guardados. Puede incluir gastos distintos de nóminas."';
                            }
                            field("JMC Variable Payroll History"; Rec."JMC Variable Payroll History")
                            {
                                ApplicationArea = All;
                                ToolTip = 'Shows signed payroll history expenses for variable person resources using the saved period and account filter.', Comment = 'ESP="Muestra los gastos con signo del histórico de nóminas de recursos persona variables, con el periodo y filtro de cuentas guardados."';
                            }
                        }
                        field("JMC Variable Payroll Cost"; Rec."JMC Variable Payroll Cost")
                        {
                            ApplicationArea = All;
                            ToolTip = 'Shows signed G/L and payroll history amounts for variable person resources, using the saved period and account filter. Other qualifying accounting expenses may also be included.', Comment = 'ESP="Muestra los importes con signo de contabilidad y del histórico de nóminas de recursos persona variables, con el periodo y filtro de cuentas guardados. Puede incluir otros gastos contables que cumplan esos filtros."';
                            Importance = Promoted;
                        }
                        field(JMCTotalDirectPersonnel; Rec."JMC Catering Direct Personnel" + Rec."JMC Industry Direct Personnel")
                        {
                            Caption = 'Total Direct Personnel Cost', Comment = 'ESP="Coste directo de personal total"';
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

                    field(JMCCateringFixedPersonnel; Rec."JMC Catering Resource Allocation" - Rec."JMC Catering Direct Personnel")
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
                    field(JMCIndustryFixedPersonnel; Rec."JMC Industry Resource Allocation" - Rec."JMC Industry Direct Personnel")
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
                Caption = 'Personnel Allocation by Activity', Comment = 'ESP="Reparto de personal por actividad"';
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
                    field(JMCCateringResultFixed; Rec."JMC Catering Resource Allocation" - Rec."JMC Catering Direct Personnel")
                    {
                        ApplicationArea = All;
                        Caption = 'Fixed Personnel', Comment = 'ESP="Personal fijo"';
                        ToolTip = 'Shows the fixed personnel cost allocated to Catering.', Comment = 'ESP="Muestra el coste de personal fijo repartido a Catering."';
                        DecimalPlaces = 2 : 2;
                    }
                    field(JMCCateringResultTotal; Rec."JMC Catering Resource Allocation")
                    {
                        ApplicationArea = All;
                        Caption = 'Total Personnel', Comment = 'ESP="Total personal"';
                        ToolTip = 'Shows direct plus fixed personnel for Catering. Some amounts may still be pending allocation to products.', Comment = 'ESP="Muestra el personal directo más el fijo de Catering. Puede haber importes pendientes de reparto a productos."';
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
                    field(JMCIndustryResultFixed; Rec."JMC Industry Resource Allocation" - Rec."JMC Industry Direct Personnel")
                    {
                        ApplicationArea = All;
                        Caption = 'Fixed Personnel', Comment = 'ESP="Personal fijo"';
                        ToolTip = 'Shows the fixed personnel cost allocated to Industry.', Comment = 'ESP="Muestra el coste de personal fijo repartido a Alimentación."';
                        DecimalPlaces = 2 : 2;
                    }
                    field(JMCIndustryResultTotal; Rec."JMC Industry Resource Allocation")
                    {
                        ApplicationArea = All;
                        Caption = 'Total Personnel', Comment = 'ESP="Total personal"';
                        ToolTip = 'Shows direct plus fixed personnel for Industry. Some amounts may still be pending allocation to products.', Comment = 'ESP="Muestra el personal directo más el fijo de Alimentación. Puede haber importes pendientes de reparto a productos."';
                        Importance = Promoted;
                        Style = Strong;
                        StyleExpr = true;
                    }
                }
            }
            group(LastCalculation)
            {
                Caption = 'Last Comparative Calculation', Comment = 'ESP="Último cálculo comparativo"';
                Editable = false;

                grid(JMCLastCalculationSummary)
                {
                    group(JMCCalculationStatus)
                    {
                        ShowCaption = false;

                        field("JMC Calculated At"; Rec."JMC Calculated At")
                        {
                            ApplicationArea = All;
                            ToolTip = 'Shows when Calculate All Costs last completed successfully. Opening the model does not update this date or its results.', Comment = 'ESP="Muestra cuándo terminó correctamente la última ejecución de Calcular todos los costes. Abrir el modelo no actualiza esta fecha ni sus resultados."';
                        }
                        field("JMC Calculation Current"; Rec."JMC Calculation Current")
                        {
                            ApplicationArea = All;
                            ToolTip = 'A check mark means that model inputs have not changed since calculation. It does not detect later changes to entries or recipes. Run Calculate All Costs to refresh the source data.', Comment = 'ESP="La marca indica que no se han cambiado los datos del modelo desde el cálculo. No detecta cambios posteriores en movimientos o recetas. Ejecute Calcular todos los costes para actualizar las fuentes."';
                        }
                    }
                    group(JMCCalculationParameters)
                    {
                        Caption = 'Calculation Parameters', Comment = 'ESP="Parámetros de cálculo"';

                        field("JMC Starting Date"; Rec."JMC Starting Date")
                        {
                            ApplicationArea = All;
                            ToolTip = 'Shows the first posting date included in the saved calculation. Accounting expenses and sales and production entries are read from this date through the ending date.', Comment = 'ESP="Muestra la primera fecha de registro incluida en el cálculo guardado. Se consultan los gastos contables y los movimientos de venta y producción desde esta fecha hasta la fecha final."';
                        }
                        field("JMC Ending Date"; Rec."JMC Ending Date")
                        {
                            ApplicationArea = All;
                            ToolTip = 'Shows the last posting date included in the saved calculation. Change the period in Calculate All Costs to calculate different dates.', Comment = 'ESP="Muestra la última fecha de registro incluida en el cálculo guardado. Para calcular otras fechas debe cambiar el periodo en Calcular todos los costes."';
                        }
                        field("JMC Account Filter"; Rec."JMC Account Filter")
                        {
                            ApplicationArea = All;
                            ToolTip = 'Shows the mandatory G/L account group used by the calculation. Accounting entries from other account groups are not considered.', Comment = 'ESP="Muestra el grupo obligatorio de cuentas contables que utiliza el cálculo. No se tienen en cuenta movimientos de otros grupos de cuentas."';
                        }
                    }
                    group(JMCFixedCostAllocation)
                    {
                        Caption = 'Fixed Cost Allocation (Structure)', Comment = 'ESP="Reparto Coste FIJO (estructura)"';

                        field("JMC Fixed Industrial Fund"; Rec."JMC Fixed Industrial Fund")
                        {
                            ApplicationArea = All;
                            ToolTip = 'Shows the net amount of fixed industrial expenses selected from accounting for the period. Credit entries reduce this amount. It is part of total structure cost. Select the amount to see the included entries.', Comment = 'ESP="Muestra el importe de los gastos industriales fijos seleccionados de contabilidad para el periodo. Los abonos reducen este importe. Forma parte del gasto de estructura total. Pulse el importe para ver los movimientos incluidos."';
                            DrillDown = true;

                            trigger OnDrillDown()
                            begin
                                ShowSummaryDetail(Rec.FieldNo("JMC Fixed Industrial Fund"));
                            end;
                        }
                        field("JMC Variable Industrial Fund"; Rec."JMC Variable Industrial Fund")
                        {
                            ApplicationArea = All;
                            ToolTip = 'This hidden field is retained for compatibility with earlier results. New calculations leave it at zero because variable industrial expenses are not allocated.', Comment = 'ESP="Este campo oculto se conserva por compatibilidad con resultados anteriores. Los nuevos cálculos lo dejan a cero porque no se reparten gastos industriales variables."';
                            Visible = false;
                        }
                        field("JMC Fixed Management Fund"; Rec."JMC Fixed Management Fund")
                        {
                            ApplicationArea = All;
                            ToolTip = 'Shows the net amount of fixed management expenses selected from accounting for the period. Credit entries reduce this amount. It is part of total structure cost. Select the amount to see the included entries.', Comment = 'ESP="Muestra el importe de los gastos de gestión fijos seleccionados de contabilidad para el periodo. Los abonos reducen este importe. Forma parte del gasto de estructura total. Pulse el importe para ver los movimientos incluidos."';
                            DrillDown = true;

                            trigger OnDrillDown()
                            begin
                                ShowSummaryDetail(Rec.FieldNo("JMC Fixed Management Fund"));
                            end;
                        }
                        field("JMC Variable Management Fund"; Rec."JMC Variable Management Fund")
                        {
                            ApplicationArea = All;
                            ToolTip = 'This hidden field is retained for compatibility with earlier results. New calculations leave it at zero because variable management expenses are not allocated.', Comment = 'ESP="Este campo oculto se conserva por compatibilidad con resultados anteriores. Los nuevos cálculos lo dejan a cero porque no se reparten gastos de gestión variables."';
                            Visible = false;
                        }
                        field("JMC Sales Pending Industrial"; Rec."JMC Sales Pending Industrial")
                        {
                            ApplicationArea = All;
                            ToolTip = 'Shows the industrial expenses that could not be distributed in the calculation against products. This amount is not included in product allocations. Select it to see which business has pending expenses and the lines that could not receive an allocation.', Comment = 'ESP="Muestra los gastos industriales que no se han podido repartir en el cálculo contra productos. Este importe no está incluido en lo asignado a los productos. Púlselo para ver qué negocio tiene gastos pendientes y las líneas que no han podido recibir reparto."';
                            DrillDown = true;

                            trigger OnDrillDown()
                            begin
                                ShowSummaryDetail(Rec.FieldNo("JMC Sales Pending Industrial"));
                            end;
                        }
                        field("JMC Sales Pending Management"; Rec."JMC Sales Pending Management")
                        {
                            ApplicationArea = All;
                            ToolTip = 'Shows the management expenses that could not be distributed in the calculation against products. This amount is not included in product allocations. Select it to see which business has pending expenses and the lines that could not receive an allocation.', Comment = 'ESP="Muestra los gastos de gestión que no se han podido repartir en el cálculo contra productos. Este importe no está incluido en lo asignado a los productos. Púlselo para ver qué negocio tiene gastos pendientes y las líneas que no han podido recibir reparto."';
                            DrillDown = true;

                            trigger OnDrillDown()
                            begin
                                ShowSummaryDetail(Rec.FieldNo("JMC Sales Pending Management"));
                            end;
                        }
                    }
                }
            }
            part(SalesLines; "JMC Cost Model Lines")
            {
                Caption = 'Calculation Against Products', Comment = 'ESP="Cálculo contra productos"';
                ApplicationArea = All;
                UpdatePropagation = Both;
                SubPageLink = "JMC Model Code" = field("JMC Code"), "JMC Allocation Method" = const(Sales);
            }
        }
    }

    actions
    {
        area(Processing)
        {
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
                    LoadPayrollComparisonVisibility();
                    CurrPage.Update(false);
                end;
            }
            action(JMCCreateMissingStructureCosts)
            {
                Caption = 'Create C01 in Recipes', Comment = 'ESP="Crear C01 en recetas"';
                ToolTip = 'Adds structure cost C01 as an amount of 1.00 to all current recipes without C01 in this company, including blocked products. Existing costs, recipe statuses and archived versions are not changed. Calculate all costs afterwards.', Comment = 'ESP="Añade el coste de estructura C01 por importe de 1,00 a todas las recetas actuales sin C01 de esta empresa, incluidos los productos bloqueados. No cambia costes existentes, estados de recetas ni versiones archivadas. Calcule todos los costes después."';
                ApplicationArea = All;
                Image = Create;

                trigger OnAction()
                var
                    jmcStructureCosts: Codeunit "JMC Structure Recipe Costs";
                    jmcCreated: Integer;
                    jmcExisting: Integer;
                    jmcConfirmQst: Label 'Create structure cost C01 with an amount of 1.00 in all current recipes without C01 in this company, including blocked products? Existing costs, recipe statuses and archived versions will not change.', Comment = 'ESP="¿Crear el coste de estructura C01 con un importe de 1,00 en todas las recetas actuales sin C01 de esta empresa, incluidos los productos bloqueados? No se cambiarán costes existentes, estados de recetas ni versiones archivadas."';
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
    end;

    local procedure LoadPayrollComparisonVisibility()
    begin
        JMCPayrollComparisonReady := Rec."JMC Payroll Comparison Ready";
        JMCComparisonUnavailable := not JMCPayrollComparisonReady;
        JMCPersonnelBreakdownReady := Rec."JMC Personnel Breakdown Ready";
        JMCFixedBreakdownUnavailable := not JMCPersonnelBreakdownReady;
        JMCPersonnelSourcesReady := Rec."JMC Personnel Sources Ready";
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
        JMCManualCateringPct: Text[50];
        JMCManualIndustryPct: Text[50];
        JMCPayrollComparisonReady: Boolean;
        JMCComparisonUnavailable: Boolean;
        JMCPersonnelBreakdownReady: Boolean;
        JMCPersonnelSourcesReady: Boolean;
        JMCFixedBreakdownUnavailable: Boolean;
        JMCPayrollUnavailableLbl: Label 'Calculate all costs to see this comparison.', Comment = 'ESP="Calcule todos los costes para ver esta comparación."';
        JMCFixedBreakdownUnavailableLbl: Label 'Calculate all costs to see the fixed personnel breakdown.', Comment = 'ESP="Calcule todos los costes para ver el desglose de personal fijo."';
}
