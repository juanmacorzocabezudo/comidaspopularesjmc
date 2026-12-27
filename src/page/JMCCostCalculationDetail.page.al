page 53128 "JMC Cost Calculation Detail"
{
    Caption = 'Saved Calculation Breakdown', Comment = 'ESP="Desglose guardado del cálculo"';
    PageType = List;
    AnalysisModeEnabled = false;
    SourceTable = "JMC Cost Calculation Detail";
    SourceTableTemporary = true;
    Permissions = tabledata "JMC Cost Calculation Detail" = R;
    UsageCategory = None;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(JMCSummaryExplanation)
            {
                Caption = 'Saved Summary Explanation', Comment = 'ESP="Explicación guardada del resumen"';
                field(JMCMetric; JMCMetricCaption)
                {
                    Caption = 'Explained Summary Value', Comment = 'ESP="Dato del resumen explicado"';
                    ToolTip = 'Identifies the model summary value explained on this page. The header shows how it was obtained and the lines below show its saved detail.', Comment = 'ESP="Indica qué dato del resumen del modelo se explica en esta página. La cabecera muestra cómo se obtuvo y las líneas de abajo permiten consultar su detalle guardado."';
                    ApplicationArea = All;
                }
                field(JMCCalculatedAt; JMCFormula."JMC Calculated At")
                {
                    Caption = 'Calculation Date and Time', Comment = 'ESP="Fecha y hora del cálculo"';
                    ToolTip = 'Shows when the calculation that produced these values was saved. Opening this page does not update them.', Comment = 'ESP="Muestra cuándo se guardó el cálculo que generó estos datos. Abrir esta página no los actualiza."';
                    ApplicationArea = All;
                }
                field(JMCStartingDate; JMCFormula."JMC Starting Date")
                {
                    Caption = 'Period Starting Date', Comment = 'ESP="Fecha inicial del periodo"';
                    ToolTip = 'Shows the first day of the period used to select accounting, production and sales movements. It is not the date when the calculation was run.', Comment = 'ESP="Es el primer día del periodo utilizado para seleccionar movimientos contables, de producción y de ventas. No es la fecha en la que se ejecutó el cálculo."';
                    ApplicationArea = All;
                }
                field(JMCEndingDate; JMCFormula."JMC Ending Date")
                {
                    Caption = 'Period Ending Date', Comment = 'ESP="Fecha final del periodo"';
                    ToolTip = 'Shows the last day of the selected period, including that day. Catering assemblies may have a later posting date when their service date or event date falls within the period.', Comment = 'ESP="Es el último día del periodo seleccionado, incluido ese día. Los ensamblados de Catering pueden tener una fecha de registro posterior si su fecha de servicio o del evento está dentro del periodo."';
                    ApplicationArea = All;
                }
                field(JMCAccountFilter; JMCFormula."JMC Account Filter")
                {
                    Caption = 'Applied Account Filter', Comment = 'ESP="Filtro de cuentas aplicado"';
                    ToolTip = 'Shows the mandatory G/L account group used by the calculation. Accounting entries from other account groups are not considered.', Comment = 'ESP="Muestra el grupo obligatorio de cuentas contables que utiliza el cálculo. No se tienen en cuenta movimientos de otros grupos de cuentas."';
                    ApplicationArea = All;
                }
                field(JMCFormulaText; JMCFormulaText)
                {
                    Caption = 'Calculation Formula', Comment = 'ESP="Fórmula de cálculo"';
                    ToolTip = 'Shows how the named values in this header are combined to obtain the result. It explains the saved calculation, not a new calculation using current data.', Comment = 'ESP="Muestra cómo se combinan los datos de esta cabecera para obtener el resultado. Explica el cálculo guardado, no un cálculo nuevo con datos actuales."';
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(JMCOperandA; JMCFormula."JMC Operand A")
                {
                    Caption = 'Formula Operand A', Comment = 'ESP="Operando A"';
                    ToolTip = 'Shows the first value used in the formula above. Its name changes with the summary value being explained. This is the value saved when the model was calculated.', Comment = 'ESP="Es el primer dato que se utiliza en la fórmula de arriba. Su nombre cambia según el dato del resumen que esté consultando. Es el valor guardado al calcular el modelo."';
                    CaptionClass = '3,' + JMCOperandACaption;
                    ApplicationArea = All;
                }
                field(JMCOperandB; JMCFormula."JMC Operand B")
                {
                    Caption = 'Formula Operand B', Comment = 'ESP="Operando B"';
                    ToolTip = 'Shows the second value used in the formula above. Its name identifies what it represents. It is hidden when the formula does not need a second value.', Comment = 'ESP="Es el segundo dato que se utiliza en la fórmula de arriba. Su nombre indica qué representa. No se muestra cuando la fórmula no necesita un segundo dato."';
                    CaptionClass = '3,' + JMCOperandBCaption;
                    ApplicationArea = All;
                    Visible = JMCShowOperandB;
                }
                field(JMCResult; JMCFormula."JMC Result")
                {
                    Caption = 'Saved Calculation Result', Comment = 'ESP="Resultado del cálculo guardado"';
                    ToolTip = 'Shows the exact result saved for this summary value. It does not include manual cost changes made after that calculation.', Comment = 'ESP="Muestra el resultado exacto guardado para este dato del resumen. No incluye los cambios manuales de costes realizados después de ese cálculo."';
                    ApplicationArea = All;
                    Visible = JMCNumeric;
                }
                field(JMCGuidance; JMCGuidance)
                {
                    Caption = 'Breakdown Guidance', Comment = 'ESP="Guía del desglose"';
                    ToolTip = 'Explains in everyday language how this result was obtained and what the lines below mean. Read it before adding amounts, because some lines explain different steps of the same calculation.', Comment = 'ESP="Explica con palabras sencillas cómo se obtuvo este resultado y qué significan las líneas de abajo. Léala antes de sumar importes, porque algunas líneas explican distintos pasos del mismo cálculo."';
                    ApplicationArea = All;
                    MultiLine = true;
                }
                field(JMCPayrollSourcesHidden; JMCPayrollSourcesHiddenLbl)
                {
                    Caption = 'Personnel Source Details', Comment = 'ESP="Detalle de los orígenes de personal"';
                    ToolTip = 'Individual fixed personnel sources are available only with payroll access.', Comment = 'ESP="Los orígenes individuales del personal fijo solo están disponibles con permiso de nóminas."';
                    ApplicationArea = All;
                    Visible = JMCPayrollSourcesHidden;
                    MultiLine = true;
                }
            }
            repeater(JMCDetails)
            {
                field("JMC Detail Type"; Rec."JMC Detail Type") { ApplicationArea = All; }
                field("JMC Source Entry No."; Rec."JMC Source Entry No.") { ApplicationArea = All; }
                field("JMC Posting Date"; Rec."JMC Posting Date") { ApplicationArea = All; }
                field("JMC Effective Date"; Rec."JMC Effective Date") { ApplicationArea = All; }
                field("JMC Document No."; Rec."JMC Document No.") { ApplicationArea = All; }
                field("JMC Producer Document No."; Rec."JMC Producer Document No.") { ApplicationArea = All; }
                field("JMC Application Entry No."; Rec."JMC Application Entry No.") { ApplicationArea = All; }
                field("JMC Account No."; Rec."JMC Account No.") { ApplicationArea = All; }
                field("JMC Resource No."; Rec."JMC Resource No.") { ApplicationArea = All; }
                field("JMC Business"; Rec."JMC Business") { ApplicationArea = All; }
                field("JMC Item No."; Rec."JMC Item No.") { ApplicationArea = All; }
                field("JMC Source Item No."; Rec."JMC Source Item No.") { ApplicationArea = All; }
                field("JMC Description"; Rec."JMC Description") { ApplicationArea = All; }
                field("JMC Classification"; Rec."JMC Classification") { ApplicationArea = All; }
                field("JMC Unit Code"; Rec."JMC Unit Code") { ApplicationArea = All; }
                field("JMC Quantity"; Rec."JMC Quantity") { ApplicationArea = All; }
                field("JMC Producer Base Quantity"; Rec."JMC Producer Base Quantity") { ApplicationArea = All; }
                field("JMC Base Quantity"; Rec."JMC Base Quantity") { ApplicationArea = All; Visible = JMCAllocation; }
                field("JMC Base Recipe Cost"; Rec."JMC Base Recipe Cost") { ApplicationArea = All; Visible = false; }
                field("JMC Included"; Rec."JMC Included") { ApplicationArea = All; }
                field("JMC Source Amount"; Rec."JMC Source Amount") { ApplicationArea = All; }
                field("JMC Result"; Rec."JMC Result") { ApplicationArea = All; }
                field("JMC Issue"; Rec."JMC Issue") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(JMCAnalyzeLines)
            {
                Caption = 'Analyze Lines', Comment = 'ESP="Analizar líneas"';
                ToolTip = 'Opens the currently filtered saved lines in a separate list where you can enter analysis mode. No source data is reread and no costs are recalculated.', Comment = 'ESP="Abre las líneas guardadas con los filtros actuales en una lista independiente donde puede entrar en modo de análisis. No se vuelven a leer las fuentes ni se recalculan costes."';
                ApplicationArea = All;
                Image = AnalysisView;

                trigger OnAction()
                var
                    jmcAnalysis: Page "JMC Cost Detail Analysis";
                begin
                    jmcAnalysis.SetLines(Rec, JMCMetricCaption, JMCAllocation);
                    jmcAnalysis.Run();
                end;
            }
        }
        area(Navigation)
        {
            action(JMCOpenSource)
            {
                Caption = 'Open Current Source Movement', Comment = 'ESP="Abrir movimiento de origen actual"';
                ToolTip = 'Opens the current source movement, whose values may differ from this saved breakdown. Formula, group and model-line rows are explained by the saved operands instead.', Comment = 'ESP="Abre el movimiento de origen actual, cuyos valores pueden diferir de este desglose guardado. Las filas de fórmula, grupo y línea del modelo se explican con sus operandos guardados."';
                ApplicationArea = All;
                Image = LedgerEntries;
                Enabled = JMCSourceAvailable;

                trigger OnAction()
                var
                    jmcGLEntry: Record "G/L Entry";
                    jmcItemEntry: Record "Item Ledger Entry";
                    jmcAssembly: Record "Posted Assembly Header";
                    jmcResourceEntry: Record "Res. Ledger Entry";
                    jmcCronus: Record "JMC Cronus";
                begin
                    case Rec."JMC Detail Type" of
                        Rec."JMC Detail Type"::Accounting:
                            begin
                                jmcGLEntry.Get(Rec."JMC Source Entry No.");
                                jmcGLEntry.SetRecFilter();
                                Page.RunModal(Page::"General Ledger Entries", jmcGLEntry);
                            end;
                        Rec."JMC Detail Type"::Cronus:
                            begin
                                jmcCronus.Get(Rec."JMC Source Entry No.");
                                jmcCronus.SetRecFilter();
                                Page.RunModal(Page::"JMC Cronus", jmcCronus);
                            end;
                        Rec."JMC Detail Type"::Production:
                            if Rec."JMC Source Table ID" in [Database::"Posted Assembly Header", Database::"Posted Assembly Line"] then begin
                                jmcAssembly.Get(Rec."JMC Document No.");
                                Page.RunModal(Page::"Posted Assembly Order", jmcAssembly);
                            end else
                                if Rec."JMC Source Table ID" = Database::"Asignacion Recursos Eventos" then
                                    OpenPersonnelSource()
                                else begin
                                    jmcItemEntry.Get(Rec."JMC Source Entry No.");
                                    jmcItemEntry.SetRecFilter();
                                    Page.RunModal(Page::"Item Ledger Entries", jmcItemEntry);
                                end;
                        Rec."JMC Detail Type"::Resource:
                            if Rec."JMC Source Table ID" = 0 then begin
                                jmcResourceEntry.Get(Rec."JMC Source Entry No.");
                                jmcResourceEntry.SetRecFilter();
                                Page.RunModal(Page::"Resource Ledger Entries", jmcResourceEntry);
                            end else
                                OpenPersonnelSource();
                    end;
                end;
            }
        }
        area(Promoted)
        {
            actionref(JMCAnalyzeLinesPromoted; JMCAnalyzeLines)
            {
            }
            actionref(JMCOpenSourcePromoted; JMCOpenSource)
            {
            }
        }
    }

    trigger OnOpenPage()
    begin
        JMCFormula.TestField("JMC Model Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        JMCSourceAvailable := ((Rec."JMC Source Entry No." <> 0) and
            (Rec."JMC Detail Type" in [Rec."JMC Detail Type"::Accounting, Rec."JMC Detail Type"::Cronus, Rec."JMC Detail Type"::Production, Rec."JMC Detail Type"::Resource])) or
            ((Rec."JMC Detail Type" = Rec."JMC Detail Type"::Resource) and
             (Rec."JMC Source Table ID" in [Database::"JMC Payroll History Entry", Database::"JMC Payroll Posting Detail"])) or
            ((Rec."JMC Detail Type" = Rec."JMC Detail Type"::Production) and
             (Rec."JMC Source Table ID" in [Database::"Posted Assembly Header", Database::"Posted Assembly Line", Database::"Asignacion Recursos Eventos"]) and (Rec."JMC Document No." <> ''));
    end;

    procedure SetSummary(jmcModelCode: Code[20]; jmcFieldNo: Integer)
    var
        jmcDetail: Record "JMC Cost Calculation Detail";
        jmcCheck: Record "JMC Cost Calculation Detail";
        jmcPayrollHeader: Record "JMC Payroll Import Header";
        jmcModelRef: RecordRef;
        jmcFieldRef: FieldRef;
        jmcDetailMgt: Codeunit "JMC Cost Calculation Detail";
        jmcChangedErr: Label 'The saved calculation changed while opening its breakdown. Open the detail again.', Comment = 'ESP="El cálculo guardado cambió al abrir su desglose. Abra el detalle de nuevo."';
        jmcMissingErr: Label 'No saved breakdown exists for this result. Calculate the model again to generate its detail; existing results have not been changed.', Comment = 'ESP="Este resultado no tiene desglose guardado. Calcule de nuevo el modelo para generarlo; no se han modificado los resultados existentes."';
    begin
        jmcDetail.SetCurrentKey("JMC Model Code", "JMC Detail Type", "JMC Summary Field No.");
        jmcDetail.SetRange("JMC Model Code", jmcModelCode);
        jmcDetail.SetRange("JMC Detail Type", jmcDetail."JMC Detail Type"::Formula);
        jmcDetail.SetRange("JMC Summary Field No.", jmcFieldNo);
        if not jmcDetail.FindFirst() then
            Error(jmcMissingErr);
        JMCFormula := jmcDetail;
        jmcModelRef.Open(Database::"JMC Cost Model");
        jmcFieldRef := jmcModelRef.Field(jmcFieldNo);
        JMCMetricCaption := jmcFieldRef.Caption;
        jmcModelRef.Close();
        JMCNumeric := jmcFieldNo <> 35;
        JMCAllocation := jmcFieldNo in [13, 14, 29, 30];
        JMCLineMethod := jmcDetailMgt.HasAssemblyProductionSources(jmcModelCode);
        JMCMachineMethod := jmcDetailMgt.HasMachineProductionSources(jmcModelCode);
        JMCAllPersonnelMethod := jmcDetailMgt.HasAllPersonnelSources(jmcModelCode);
        JMCEventMachineMethod := jmcDetailMgt.HasEventMachineSources(jmcModelCode);
        JMCInclusiveStructure := jmcDetailMgt.HasPersonnelStructureTotals(jmcModelCode);
        JMCPayrollDetailsAllowed := jmcPayrollHeader.ReadPermission();
        JMCPayrollSourcesHidden := not JMCPayrollDetailsAllowed and
            (JMCFixedPersonnelOnly or (jmcFieldNo in [36, 39, 40]) or (JMCInclusiveStructure and (jmcFieldNo in [10, 13, 14])));
        SetExplanation(jmcFieldNo);
        Rec.Reset();
        Rec.DeleteAll(false);
        jmcDetail.Reset();
        jmcDetail.SetRange("JMC Model Code", jmcModelCode);
        jmcDetail.SetRange("JMC Calculated At", JMCFormula."JMC Calculated At");
        if jmcDetail.FindSet() then
            repeat
                if ShowDetail(jmcDetail, jmcFieldNo) then begin
                    Rec := jmcDetail;
                    Rec.Insert(false);
                end;

            until jmcDetail.Next() = 0;
        jmcCheck.SetRange("JMC Model Code", jmcModelCode);
        jmcCheck.SetRange("JMC Detail Type", jmcCheck."JMC Detail Type"::Formula);
        jmcCheck.SetRange("JMC Summary Field No.", jmcFieldNo);
        if not jmcCheck.FindFirst() then
            Error(jmcChangedErr);
        if jmcCheck.SystemId <> JMCFormula.SystemId then
            Error(jmcChangedErr);
    end;

    procedure SetFixedPersonnelSummary(jmcModelCode: Code[20]; jmcFieldNo: Integer)
    var
        jmcModel: Record "JMC Cost Model";
        jmcSaved: Record "JMC Cost Calculation Detail";
        jmcFixedShare: Decimal;
        jmcFixedGuideLbl: Label 'The result is this business''s share of fixed personnel, excluding direct personnel. The rows show the sources and deductions for both businesses before allocation.', Comment = 'ESP="El resultado es la parte de personal fijo de este negocio, sin personal directo. Las filas muestran los orígenes y descuentos de ambos negocios antes del reparto."';
        jmcSnapshotGuideLbl: Label 'These values were saved during the last calculation; opening this page does not recalculate them.', Comment = 'ESP="Son datos del último cálculo guardado; abrir esta página no los recalcula."';
        jmcShareFormulaLbl: Label 'ROUND(%1 * %2 / 100)', Locked = true;
        jmcRemainingFormulaLbl: Label '%1 - ROUND(%1 * %2 / 100)', Locked = true;
        jmcMissingErr: Label 'The saved fixed personnel breakdown is incomplete. Calculate all costs again.', Comment = 'ESP="El desglose guardado de personal fijo está incompleto. Calcule todos los costes de nuevo."';
    begin
        if not (jmcFieldNo in [jmcModel.FieldNo("JMC Industry Resource Allocation"), jmcModel.FieldNo("JMC Catering Resource Allocation")]) then
            Error(jmcMissingErr);
        JMCFixedPersonnelOnly := true;
        SetSummary(jmcModelCode, jmcFieldNo);
        jmcFixedShare := JMCFormula."JMC Operand A";
        jmcSaved.SetRange("JMC Model Code", jmcModelCode);
        jmcSaved.SetRange("JMC Detail Type", jmcSaved."JMC Detail Type"::Formula);
        jmcSaved.SetRange("JMC Calculated At", JMCFormula."JMC Calculated At");
        jmcSaved.SetRange("JMC Summary Field No.", jmcModel.FieldNo("JMC Fixed Resource Cost"));
        if not jmcSaved.FindFirst() then
            Error(jmcMissingErr);
        JMCFormula."JMC Operand A" := jmcSaved."JMC Result";
        jmcSaved.SetRange("JMC Summary Field No.", jmcModel.FieldNo("JMC Catering Allocation"));
        if JMCInclusiveStructure then begin
            jmcSaved.SetRange("JMC Summary Field No.");
            jmcSaved.SetRange("JMC Detail Type", jmcSaved."JMC Detail Type"::"Business Fund");
            jmcSaved.SetRange("JMC Business", 'CATERING');
            jmcSaved.SetRange("JMC Classification", jmcSaved."JMC Classification"::"Industrial Manufacturing Cost");
        end;
        if not jmcSaved.FindFirst() then
            Error(jmcMissingErr);
        JMCFormula."JMC Operand B" := jmcSaved."JMC Operand B";
        JMCFormula."JMC Result" := jmcFixedShare;
        JMCOperandACaption := jmcModel.FieldCaption("JMC Fixed Resource Cost");
        JMCOperandBCaption := jmcModel.FieldCaption("JMC Catering Resource Pct.");
        JMCShowOperandB := true;
        if jmcFieldNo = jmcModel.FieldNo("JMC Catering Resource Allocation") then
            JMCFormulaText := StrSubstNo(jmcShareFormulaLbl, JMCOperandACaption, JMCOperandBCaption)
        else
            JMCFormulaText := StrSubstNo(jmcRemainingFormulaLbl, JMCOperandACaption, JMCOperandBCaption);
        JMCGuidance := jmcFixedGuideLbl + ' ' + jmcSnapshotGuideLbl;
    end;

    local procedure OpenPersonnelSource()
    var
        jmcEntry: Record "G/L Entry";
        jmcHeader: Record "Assembly Header";
        jmcPostedHeader: Record "Posted Assembly Header";
        jmcAssignment: Record "Asignacion Recursos Eventos";
        jmcPayrollHistory: Record "JMC Payroll History Entry";
        jmcPayrollDetail: Record "JMC Payroll Posting Detail";
        jmcPayrollHeader: Record "JMC Payroll Import Header";
        jmcSource: RecordRef;
    begin
        case Rec."JMC Source Table ID" of
            Database::"JMC Payroll History Entry":
                begin
                    jmcSource.Open(Database::"JMC Payroll History Entry");
                    jmcSource.Get(Rec."JMC Source Record ID");
                    jmcSource.SetTable(jmcPayrollHistory);
                    jmcPayrollHistory.SetRecFilter();
                    Page.RunModal(Page::"JMC Payroll History Entries", jmcPayrollHistory);
                end;
            Database::"JMC Payroll Posting Detail":
                begin
                    jmcSource.Open(Database::"JMC Payroll Posting Detail");
                    jmcSource.Get(Rec."JMC Source Record ID");
                    jmcSource.SetTable(jmcPayrollDetail);
                    jmcPayrollHeader.Get(jmcPayrollDetail."JMC Import No.");
                    Page.RunModal(Page::"JMC Payroll Import", jmcPayrollHeader);
                end;
            Database::"G/L Entry":
                begin
                    jmcEntry.Get(Rec."JMC Source Entry No.");
                    jmcEntry.SetRecFilter();
                    Page.RunModal(Page::"General Ledger Entries", jmcEntry);
                end;
            Database::"Assembly Line":
                begin
                    jmcHeader.Get(jmcHeader."Document Type"::Order, Rec."JMC Document No.");
                    jmcHeader.SetRecFilter();
                    Page.RunModal(Page::"Assembly Order", jmcHeader);
                end;
            Database::"Posted Assembly Line":
                begin
                    jmcPostedHeader.Get(Rec."JMC Document No.");
                    jmcPostedHeader.SetRecFilter();
                    Page.RunModal(Page::"Posted Assembly Order", jmcPostedHeader);
                end;
            Database::"Asignacion Recursos Eventos":
                begin
                    jmcAssignment.Get(Rec."JMC Document No.", Rec."JMC Source Entry No.", Rec."JMC Resource No.");
                    jmcAssignment.SetRecFilter();
                    Page.RunModal(Page::"JMC Res. Assignment Catering", jmcAssignment);
                end;
        end;
    end;

    local procedure SetExplanation(jmcFieldNo: Integer)
    var
        jmcModel: Record "JMC Cost Model";
        jmcUnknownErr: Label 'No explanation is available for summary field %1.', Comment = 'ESP="No hay una explicación disponible para el campo de resumen %1."';
        jmcIndustrialCateringLbl: Label 'Industrial Cost Pending in Catering', Comment = 'ESP="Coste industrial pendiente en Catering"';
        jmcIndustrialIndustryLbl: Label 'Industrial Cost Pending in Industry', Comment = 'ESP="Coste industrial pendiente en Alimentación"';
        jmcManagementCateringLbl: Label 'Management Cost Pending in Catering', Comment = 'ESP="Coste de gestión pendiente en Catering"';
        jmcManagementIndustryLbl: Label 'Management Cost Pending in Industry', Comment = 'ESP="Coste de gestión pendiente en Alimentación"';
        jmcResourceCateringLbl: Label 'Personnel Cost Pending in Catering', Comment = 'ESP="Coste de personal pendiente en Catering"';
        jmcResourceIndustryLbl: Label 'Personnel Cost Pending in Industry', Comment = 'ESP="Coste de personal pendiente en Alimentación"';
        jmcTotalFormulaLbl: Label 'Industrial and management structure costs', Comment = 'ESP="Costes de estructura industriales y de gestión"';
        jmcPersonnelLbl: Label 'Fixed Personnel', Comment = 'ESP="Personal fijo"';
        jmcInclusiveTotalGuideLbl: Label 'Adds configured accounting and Cronus structure expenses excluding people, fixed personnel after deductions and MAX(variable payroll - direct personnel, 0). Direct costs are not added to structure or product Total Cost.', Comment = 'ESP="Suma los gastos de estructura configurados de contabilidad y Cronus excluyendo personas, el personal fijo tras descuentos y MAX(nóminas variables - personal directo, 0). Los costes directos no se añaden a la estructura ni al Total coste del producto."';
        jmcInclusiveBusinessGuideLbl: Label 'Adds this business''s industrial and management structure allocation to its fixed personnel share. Fixed personnel is allocated by actual production quantity. Direct costs are not added. Allocated amounts plus pending amounts reconcile to this total.', Comment = 'ESP="Suma el reparto de estructura industrial y de gestión de este negocio a su parte de personal fijo. El personal fijo se reparte por cantidad real de fabricación. No se añaden costes directos. Los importes repartidos más los pendientes concilian con este total."';
        jmcFixedResourceFundGuideLbl: Label 'Shows only this business''s share of fixed personnel structure. Direct personnel is excluded. Source rows show the fixed personnel before business allocation; do not add them to the fund or product allocations.', Comment = 'ESP="Muestra solo la parte de estructura de personal fijo de este negocio. Se excluye el personal directo. Los orígenes muestran el personal fijo antes del reparto por negocio; no los sume al fondo ni al reparto por producto."';
        jmcTotalGuideLbl: Label 'Adds the industrial and management funds. In the current method, the industrial fund includes positive unapplied variable payroll. Cronus expenses contribute with the opposite sign to their original amount.', Comment = 'ESP="Suma los fondos industrial y de gestión. En el método actual, el fondo industrial incluye las nóminas variables positivas no aplicadas. Los gastos de Cronus aportan con el signo contrario al importe original."';
        jmcIndustrialGuideLbl: Label 'Adds fixed industrial G/L entries, eligible Cronus expenses and the positive unapplied payroll amount. Cronus expenses contribute with the opposite sign to their original amount.', Comment = 'ESP="Suma los movimientos contables industriales fijos, los gastos de Cronus válidos y el importe positivo de nóminas no aplicadas. Cronus aporta con el signo contrario al importe original."';
        jmcOldIndustrialGuideLbl: Label 'Adds fixed industrial G/L entries and eligible Cronus expenses. This older calculation does not include unapplied payroll.', Comment = 'ESP="Suma los movimientos contables industriales fijos y los gastos de Cronus válidos. Este cálculo anterior no incluye las nóminas no aplicadas."';
        jmcPayrollGuideLbl: Label 'Variable payroll minus direct personnel, limited to a minimum of zero. Direct personnel includes people of any cost type. This amount is included in industrial structure.', Comment = 'ESP="Nóminas variables menos personal directo, con un mínimo de cero. El personal directo incluye personas de cualquier tipo de coste. Este importe se incluye en la estructura industrial."';
        jmcDirectTotalLbl: Label 'Assembly Personnel Cost', Comment = 'ESP="Coste de personal ensamblados"';
        jmcIndustrialAccountingLbl: Label 'Industrial P&L Structure Expense', Comment = 'ESP="Gasto industrial de estructura PYG"';
        jmcManagementGuideLbl: Label 'Adds fixed management G/L entries and eligible Cronus expenses. Cronus expenses contribute with the opposite sign to their original amount.', Comment = 'ESP="Suma los movimientos contables fijos de gestión y los gastos de Cronus válidos. Cronus aporta con el signo contrario al importe original."';
        jmcProductionGuideLbl: Label 'Only included rows count. This older breakdown uses the method shown in its saved rows; calculate all costs again to use the current method.', Comment = 'ESP="Solo cuentan las filas incluidas. Este desglose antiguo conserva el método reflejado en sus filas; calcule todos los costes de nuevo para usar el método actual."';
        jmcCateringPctGuideLbl: Label 'Catering production cost as a percentage of the combined production cost of both businesses. Only included rows count.', Comment = 'ESP="Porcentaje del coste de producción de Catering sobre el total de ambos negocios. Solo cuentan las filas incluidas."';
        jmcIndustryPctGuideLbl: Label 'The percentage remaining after subtracting the Catering percentage from 100.', Comment = 'ESP="Es el porcentaje que queda al restar de 100 el porcentaje de Catering."';
        jmcLineProductionGuideLbl: Label 'Adds costs from posted assembly lines other than resources. Negative totals per parent item are set to zero. Selected assembly rows contribute zero.', Comment = 'ESP="Suma los costes de las líneas de ensamblados registrados que no son recursos. Los totales negativos por producto principal se ajustan a cero. Las filas de ensamblados seleccionados aportan cero."';
        jmcMachineProductionGuideLbl: Label 'Adds posted assembly line costs, including machines but excluding people. Negative totals per parent item are set to zero. Selected assembly rows contribute zero.', Comment = 'ESP="Suma los costes de las líneas de ensamblados registrados, incluidas las máquinas y excluidas las personas. Los totales negativos por producto principal se ajustan a cero. Las filas de ensamblados seleccionados aportan cero."';
        jmcInclusiveProductionGuideLbl: Label 'Direct personnel, rounded to cents, is included in this total; do not add it again.', Comment = 'ESP="El personal directo, redondeado a céntimos, ya está incluido en este total; no lo sume otra vez."';
        jmcProductionWithoutPersonnelLbl: Label 'Production excluding Direct Personnel', Comment = 'ESP="Producción sin personal directo"';
        jmcEventMachineGuideLbl: Label 'Catering also includes machines from completed or rejected events in the period: quantity times unit cost. These costs are not assigned to a specific product.', Comment = 'ESP="Catering incluye también las máquinas de eventos realizados o rechazados del periodo: cantidad por coste unitario. Estos costes no se asignan a un producto concreto."';
        jmcLinePctGuideLbl: Label 'Uses each business''s production cost and direct personnel. Direct personnel is rounded to cents; fixed personnel is allocated afterwards.', Comment = 'ESP="Utiliza el coste de producción y el personal directo de cada negocio. El personal directo se redondea a céntimos; el fijo se reparte después."';
        jmcCateringBaseLbl: Label 'Catering Production and Direct Personnel', Comment = 'ESP="Producción y personal directo Catering"';
        jmcIndustryBaseLbl: Label 'Industry Production and Direct Personnel', Comment = 'ESP="Producción y personal directo Alimentación"';
        jmcPrefixGuideLbl: Label 'The parent item prefix determines the business: CA for Catering and PT for Alimentacion.', Comment = 'ESP="El prefijo del producto principal determina el negocio: CA para Catering y PT para Alimentación."';
        jmcCateringFundGuideLbl: Label 'Applies the saved Catering percentage to the total structure cost.', Comment = 'ESP="Aplica el porcentaje de Catering guardado al gasto total de estructura."';
        jmcIndustryFundGuideLbl: Label 'Industry receives the structure cost remaining after the Catering allocation.', Comment = 'ESP="Alimentación recibe el gasto de estructura que queda tras el reparto a Catering."';
        jmcSalesPendingGuideLbl: Label 'Shows the amount not allocated to products in either business. Excluded product rows explain why; do not add them to the pending amount.', Comment = 'ESP="Muestra el importe sin repartir a productos en ambos negocios. Las filas excluidas explican el motivo; no las sume al importe pendiente."';
        jmcResourceCostGuideLbl: Label 'Adds fixed personnel expenses from accounting and payroll history, excluding closing entries and balance sheet accounts. Subtracts full configured annual deductions, with a minimum result of zero.', Comment = 'ESP="Suma los gastos de personal fijo de contabilidad e histórico de nóminas, sin cierres ni cuentas de balance. Resta los descuentos anuales completos, con un mínimo de cero."';
        jmcResourceFundGuideLbl: Label 'Adds direct personnel to this business''s share of fixed personnel. The rows show sources, allocation and pending amounts.', Comment = 'ESP="Suma el personal directo a la parte de personal fijo de este negocio. Las filas muestran orígenes, reparto e importes pendientes."';
        jmcDirectPersonnelGuideLbl: Label 'Adds non-fixed resource costs assigned directly by source: posted assembly lines and outstanding assembly order quantities belong to Industry; eligible event assignments belong to Catering.', Comment = 'ESP="Suma los costes de recursos no fijos asignados directamente según su origen: las líneas de ensamblado registradas y las cantidades pendientes de pedidos corresponden a Alimentación; las asignaciones a eventos válidos corresponden a Catering."';
        jmcLineDirectPersonnelGuideLbl: Label 'Adds non-fixed person resource costs from selected posted assemblies, classified by parent item prefix. Catering also includes eligible event assignments.', Comment = 'ESP="Suma los costes de recursos de tipo persona no fijos de los ensamblados registrados seleccionados, clasificados por el prefijo del producto principal. Catering incluye además las asignaciones a eventos válidos."';
        jmcAllPersonnelGuideLbl: Label 'Adds personnel costs from selected assemblies, regardless of cost type. Catering also includes eligible events. Fixed resources can also contribute separately through fixed personnel costs.', Comment = 'ESP="Suma el coste del personal de los ensamblados seleccionados, sea cual sea su tipo de coste. Catering incluye además los eventos válidos. Los recursos fijos también pueden aportar costes de personal fijo por separado."';
        jmcFixedShareLbl: Label 'Fixed Personnel Share', Comment = 'ESP="Parte de personal fijo"';
        jmcResourcePendingGuideLbl: Label 'Personnel cost not allocated because a business had no eligible production quantity.', Comment = 'ESP="Coste de personal sin repartir porque un negocio no tenía cantidad de fabricación apta."';
        jmcDimensionGuideLbl: Label 'LINEA identifies the business of each production movement: CATERING or ALIMENTACION. Only included rows count towards the percentages. Movements with no business are not counted; their exclusion reason appears below.', Comment = 'ESP="LINEA identifica el negocio de cada movimiento de producción: CATERING o ALIMENTACION. Solo cuentan para los porcentajes las filas incluidas. Los movimientos sin negocio no cuentan; debajo se indica por qué se han excluido."';
        jmcAllocationGuideLbl: Label 'Business Cost, Unit Group and Allocation rows are steps of the same calculation; do not add them together. Allocation rows show each product''s share.', Comment = 'ESP="Coste del negocio, Grupo de unidad y Reparto son pasos del mismo cálculo; no los sume entre sí. Reparto muestra la parte de cada producto."';
        jmcSnapshotGuideLbl: Label 'These values were saved during the last calculation. Later changes are not included; opening this page does not recalculate them.', Comment = 'ESP="Son datos del último cálculo guardado. No incluyen cambios posteriores; abrir esta página no los recalcula."';
    begin
        Clear(JMCOperandACaption);
        Clear(JMCOperandBCaption);
        case jmcFieldNo of
            jmcModel.FieldNo("JMC Total Structure Cost"):
                begin
                    JMCOperandACaption := jmcModel.FieldCaption("JMC Fixed Industrial Fund");
                    JMCOperandBCaption := jmcModel.FieldCaption("JMC Fixed Management Fund");
                    JMCGuidance := jmcTotalGuideLbl;
                    if JMCInclusiveStructure then begin
                        JMCOperandACaption := jmcTotalFormulaLbl;
                        JMCOperandBCaption := jmcPersonnelLbl;
                        JMCGuidance := jmcInclusiveTotalGuideLbl;
                    end;
                end;
            jmcModel.FieldNo("JMC Fixed Industrial Fund"):
                begin
                    JMCOperandACaption := jmcModel.FieldCaption("JMC Fixed Industrial Fund");
                    if JMCFormula."JMC Formula" = 'A + B' then begin
                        JMCOperandACaption := jmcIndustrialAccountingLbl;
                        JMCOperandBCaption := jmcModel.FieldCaption("JMC Unapplied Payroll Cost");
                    end;
                    JMCGuidance := jmcOldIndustrialGuideLbl;
                    if JMCFormula."JMC Formula" = 'A + B' then
                        JMCGuidance := jmcIndustrialGuideLbl;
                end;
            jmcModel.FieldNo("JMC Unapplied Payroll Cost"):
                begin
                    JMCOperandACaption := jmcModel.FieldCaption("JMC Variable Payroll Cost");
                    JMCOperandBCaption := jmcDirectTotalLbl;
                    JMCGuidance := jmcPayrollGuideLbl;
                end;
            jmcModel.FieldNo("JMC Fixed Management Fund"):
                begin
                    JMCOperandACaption := jmcModel.FieldCaption("JMC Fixed Management Fund");
                    JMCGuidance := jmcManagementGuideLbl;
                end;
            jmcModel.FieldNo("JMC Catering Production Cost"), jmcModel.FieldNo("JMC Industry Production Cost"):
                begin
                    if jmcFieldNo = jmcModel.FieldNo("JMC Catering Production Cost") then
                        JMCOperandACaption := jmcModel.FieldCaption("JMC Catering Production Cost")
                    else
                        JMCOperandACaption := jmcModel.FieldCaption("JMC Industry Production Cost");
                    JMCGuidance := jmcProductionGuideLbl;
                    if JMCLineMethod then
                        JMCGuidance := jmcLineProductionGuideLbl;
                    if JMCMachineMethod then
                        JMCGuidance := jmcMachineProductionGuideLbl;
                    if JMCEventMachineMethod and (jmcFieldNo = jmcModel.FieldNo("JMC Catering Production Cost")) then
                        JMCGuidance += ' ' + jmcEventMachineGuideLbl;
                    if JMCFormula."JMC Formula" = 'A + B' then begin
                        JMCOperandACaption := jmcProductionWithoutPersonnelLbl;
                        JMCOperandBCaption := jmcModel.FieldCaption("JMC Catering Direct Personnel");
                        if jmcFieldNo = jmcModel.FieldNo("JMC Industry Production Cost") then
                            JMCOperandBCaption := jmcModel.FieldCaption("JMC Industry Direct Personnel");
                        JMCGuidance += ' ' + jmcInclusiveProductionGuideLbl;
                    end;
                end;
            jmcModel.FieldNo("JMC Catering Structure Pct."):
                begin
                    JMCOperandACaption := jmcModel.FieldCaption("JMC Catering Production Cost");
                    JMCOperandBCaption := jmcModel.FieldCaption("JMC Industry Production Cost");
                    JMCGuidance := jmcCateringPctGuideLbl;
                    if JMCLineMethod then begin
                        JMCOperandACaption := jmcCateringBaseLbl;
                        JMCOperandBCaption := jmcIndustryBaseLbl;
                        JMCGuidance := jmcLinePctGuideLbl;
                    end;
                end;
            jmcModel.FieldNo("JMC Industry Structure Pct."):
                begin
                    JMCOperandACaption := jmcModel.FieldCaption("JMC Catering Structure Pct.");
                    JMCGuidance := jmcIndustryPctGuideLbl;
                    if JMCLineMethod then
                        JMCGuidance := jmcLinePctGuideLbl;
                end;
            jmcModel.FieldNo("JMC Catering Allocation"):
                begin
                    JMCOperandACaption := jmcModel.FieldCaption("JMC Total Structure Cost");
                    JMCOperandBCaption := jmcModel.FieldCaption("JMC Catering Resource Pct.");
                    JMCGuidance := jmcCateringFundGuideLbl;
                    if JMCInclusiveStructure then begin
                        JMCOperandACaption := jmcTotalFormulaLbl;
                        JMCOperandBCaption := jmcPersonnelLbl;
                        JMCGuidance := jmcInclusiveBusinessGuideLbl;
                    end;
                end;
            jmcModel.FieldNo("JMC Industry Allocation"):
                begin
                    JMCOperandACaption := jmcModel.FieldCaption("JMC Total Structure Cost");
                    JMCOperandBCaption := jmcModel.FieldCaption("JMC Catering Allocation");
                    JMCGuidance := jmcIndustryFundGuideLbl;
                    if JMCInclusiveStructure then begin
                        JMCOperandACaption := jmcTotalFormulaLbl;
                        JMCOperandBCaption := jmcPersonnelLbl;
                        JMCGuidance := jmcInclusiveBusinessGuideLbl;
                    end;
                end;
            jmcModel.FieldNo("JMC Production Dimension"):
                begin
                    JMCOperandACaption := jmcModel.FieldCaption("JMC Catering Production Cost");
                    JMCOperandBCaption := jmcModel.FieldCaption("JMC Industry Production Cost");
                    JMCGuidance := jmcDimensionGuideLbl;
                    if JMCLineMethod then
                        JMCGuidance := jmcPrefixGuideLbl;
                end;
            jmcModel.FieldNo("JMC Sales Pending Industrial"):
                begin
                    JMCOperandACaption := jmcIndustrialCateringLbl;
                    JMCOperandBCaption := jmcIndustrialIndustryLbl;
                    JMCGuidance := jmcSalesPendingGuideLbl;
                end;
            jmcModel.FieldNo("JMC Sales Pending Management"):
                begin
                    JMCOperandACaption := jmcManagementCateringLbl;
                    JMCOperandBCaption := jmcManagementIndustryLbl;
                    JMCGuidance := jmcSalesPendingGuideLbl;
                end;
            jmcModel.FieldNo("JMC Fixed Resource Cost"):
                begin
                    JMCOperandACaption := jmcModel.FieldCaption("JMC Fixed Resource Cost");
                    JMCGuidance := jmcResourceCostGuideLbl;
                end;
            jmcModel.FieldNo("JMC Industry Resource Allocation"), jmcModel.FieldNo("JMC Catering Resource Allocation"):
                begin
                    JMCOperandACaption := jmcFixedShareLbl;
                    if jmcFieldNo = jmcModel.FieldNo("JMC Industry Resource Allocation") then
                        JMCOperandBCaption := jmcModel.FieldCaption("JMC Industry Direct Personnel")
                    else
                        JMCOperandBCaption := jmcModel.FieldCaption("JMC Catering Direct Personnel");
                    JMCGuidance := jmcResourceFundGuideLbl;
                    if JMCInclusiveStructure then begin
                        Clear(JMCOperandBCaption);
                        JMCGuidance := jmcFixedResourceFundGuideLbl;
                    end;
                end;
            jmcModel.FieldNo("JMC Industry Direct Personnel"), jmcModel.FieldNo("JMC Catering Direct Personnel"):
                begin
                    if jmcFieldNo = jmcModel.FieldNo("JMC Industry Direct Personnel") then
                        JMCOperandACaption := jmcModel.FieldCaption("JMC Industry Direct Personnel")
                    else
                        JMCOperandACaption := jmcModel.FieldCaption("JMC Catering Direct Personnel");
                    JMCGuidance := jmcDirectPersonnelGuideLbl;
                    if JMCLineMethod then
                        JMCGuidance := jmcLineDirectPersonnelGuideLbl;
                    if JMCAllPersonnelMethod then
                        JMCGuidance := jmcAllPersonnelGuideLbl;
                end;
            jmcModel.FieldNo("JMC Resource Cost Pending"):
                begin
                    JMCOperandACaption := jmcResourceCateringLbl;
                    JMCOperandBCaption := jmcResourceIndustryLbl;
                    JMCGuidance := jmcResourcePendingGuideLbl;
                end;
            else
                Error(jmcUnknownErr, jmcFieldNo);
        end;
        JMCShowOperandB := JMCOperandBCaption <> '';
        SetFormulaText();
        if (jmcFieldNo = jmcModel.FieldNo("JMC Total Structure Cost")) and not JMCInclusiveStructure then
            JMCFormulaText := jmcTotalFormulaLbl;
        if jmcFieldNo in [jmcModel.FieldNo("JMC Catering Allocation"), jmcModel.FieldNo("JMC Industry Allocation")] then
            JMCGuidance += ' ' + jmcAllocationGuideLbl;
        JMCGuidance += ' ' + jmcSnapshotGuideLbl;
    end;

    local procedure SetFormulaText()
    var
        jmcSumLbl: Label '%1 + %2', Locked = true;
        jmcDifferenceLbl: Label '%1 - %2', Locked = true;
        jmcShareLbl: Label '%1 / (%1 + %2) * 100', Locked = true;
        jmcRemainingPctLbl: Label '100 - %1', Locked = true;
        jmcPercentageLbl: Label '%1 * %2 / 100', Locked = true;
        jmcNonnegativeDifferenceLbl: Label 'MAX(%1 - %2, 0)', Locked = true;
        jmcDimensionLbl: Label 'Production grouped by LINEA: CATERING or ALIMENTACION', Comment = 'ESP="Producción agrupada por LINEA: CATERING o ALIMENTACION"';
        jmcPrefixLbl: Label 'Production grouped by item prefix: CA or PT', Comment = 'ESP="Producción agrupada por prefijo del producto: CA o PT"';
    begin
        case JMCFormula."JMC Formula" of
            'A':
                JMCFormulaText := JMCOperandACaption;
            'A + B':
                JMCFormulaText := StrSubstNo(jmcSumLbl, JMCOperandACaption, JMCOperandBCaption);
            'A - B':
                JMCFormulaText := StrSubstNo(jmcDifferenceLbl, JMCOperandACaption, JMCOperandBCaption);
            'MAX(A - B, 0)':
                JMCFormulaText := StrSubstNo(jmcNonnegativeDifferenceLbl, JMCOperandACaption, JMCOperandBCaption);
            'A / (A + B) * 100':
                JMCFormulaText := StrSubstNo(jmcShareLbl, JMCOperandACaption, JMCOperandBCaption);
            '100 - A':
                JMCFormulaText := StrSubstNo(jmcRemainingPctLbl, JMCOperandACaption);
            'A * B / 100':
                JMCFormulaText := StrSubstNo(jmcPercentageLbl, JMCOperandACaption, JMCOperandBCaption);
            'LINEA: CATERING | ALIMENTACION':
                JMCFormulaText := jmcDimensionLbl;
            'PREFIX: CA | PT':
                JMCFormulaText := jmcPrefixLbl;
            else
                JMCFormulaText := JMCFormula."JMC Formula";
        end;
    end;

    local procedure ShowDetail(jmcDetail: Record "JMC Cost Calculation Detail"; jmcFieldNo: Integer): Boolean
    var
        jmcCategory: Enum "JMC Cost Classification";
    begin
        if not JMCPayrollDetailsAllowed then
            if (jmcDetail."JMC Source Table ID" in [Database::"JMC Payroll History Entry", Database::"JMC Payroll Posting Detail"]) or
               ((jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Resource) and (jmcDetail."JMC Business" = ''))
            then
                exit(false);
        if JMCFixedPersonnelOnly then
            exit((jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Resource) and (jmcDetail."JMC Business" = ''));
        // Rows saved by the retired recipe calculation are not part of the current explanation.
        if (jmcDetail."JMC Detail Type" in [jmcDetail."JMC Detail Type"::Allocation, jmcDetail."JMC Detail Type"::"Unit Group", jmcDetail."JMC Detail Type"::Pending]) and
           (jmcDetail."JMC Method" <> jmcDetail."JMC Method"::Sales)
        then
            exit(false);
        case jmcFieldNo of
            10:
                exit((jmcDetail."JMC Detail Type" in [jmcDetail."JMC Detail Type"::Accounting, jmcDetail."JMC Detail Type"::Cronus]) or
                     (JMCInclusiveStructure and (jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Resource) and (jmcDetail."JMC Business" = '')) or
                     ((jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Formula) and (jmcDetail."JMC Summary Field No." = 55)));
            25, 27:
                begin
                    if jmcFieldNo = 25 then
                        jmcCategory := jmcCategory::"Industrial Manufacturing Cost"
                    else
                        jmcCategory := jmcCategory::"Full Management Cost";
                    exit(((jmcDetail."JMC Detail Type" in [jmcDetail."JMC Detail Type"::Accounting, jmcDetail."JMC Detail Type"::Cronus]) and (jmcDetail."JMC Classification" = jmcCategory)) or
                         ((jmcFieldNo = 25) and (jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Formula) and (jmcDetail."JMC Summary Field No." = 55)));
                end;
            11, 12:
                exit((jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Production) or
                     (JMCLineMethod and (jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Resource) and (jmcDetail."JMC Business" <> '')));
            35:
                exit(jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Production);
            33:
                exit(((jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Production) or
                     ((JMCFormula."JMC Formula" = 'A + B') and (jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Resource))) and (jmcDetail."JMC Business" = 'CATERING'));
            34:
                exit(((jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Production) or
                     ((JMCFormula."JMC Formula" = 'A + B') and (jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Resource))) and (jmcDetail."JMC Business" = 'ALIMENTACION'));
            36:
                exit((jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Resource) and (jmcDetail."JMC Business" = ''));
            42, 43:
                exit((jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Resource) and
                     (((jmcFieldNo = 42) and (jmcDetail."JMC Business" = 'CATERING')) or ((jmcFieldNo = 43) and (jmcDetail."JMC Business" = 'ALIMENTACION'))));
            39, 40:
                if JMCInclusiveStructure then
                    exit(((jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Resource) and (jmcDetail."JMC Business" = '')) or
                         ((jmcDetail."JMC Detail Type" in [jmcDetail."JMC Detail Type"::"Resource Fund", jmcDetail."JMC Detail Type"::"Resource Allocation", jmcDetail."JMC Detail Type"::"Resource Pending"]) and
                          (((jmcFieldNo = 39) and (jmcDetail."JMC Business" = 'ALIMENTACION')) or ((jmcFieldNo = 40) and (jmcDetail."JMC Business" = 'CATERING')))))
                else
                    exit((jmcDetail."JMC Detail Type" in [jmcDetail."JMC Detail Type"::Resource, jmcDetail."JMC Detail Type"::"Resource Fund", jmcDetail."JMC Detail Type"::"Resource Allocation", jmcDetail."JMC Detail Type"::"Resource Pending"]) and
                         (((jmcFieldNo = 39) and (jmcDetail."JMC Business" = 'ALIMENTACION')) or ((jmcFieldNo = 40) and (jmcDetail."JMC Business" = 'CATERING'))));
            41:
                exit(jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::"Resource Pending");
            13, 14:
                exit(((jmcDetail."JMC Detail Type" in [jmcDetail."JMC Detail Type"::Allocation, jmcDetail."JMC Detail Type"::"Unit Group", jmcDetail."JMC Detail Type"::"Business Fund", jmcDetail."JMC Detail Type"::Pending]) or
                      (JMCInclusiveStructure and (jmcDetail."JMC Detail Type" in [jmcDetail."JMC Detail Type"::"Resource Fund", jmcDetail."JMC Detail Type"::"Resource Allocation", jmcDetail."JMC Detail Type"::"Resource Pending"]))) and
                     (((jmcFieldNo = 13) and (jmcDetail."JMC Business" = 'CATERING')) or ((jmcFieldNo = 14) and (jmcDetail."JMC Business" = 'ALIMENTACION'))));
            29, 30:
                begin
                    if jmcFieldNo = 29 then
                        jmcCategory := jmcCategory::"Industrial Manufacturing Cost"
                    else
                        jmcCategory := jmcCategory::"Full Management Cost";
                    exit((jmcDetail."JMC Classification" = jmcCategory) and
                         ((jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Pending) or
                          ((jmcDetail."JMC Detail Type" = jmcDetail."JMC Detail Type"::Allocation) and not jmcDetail."JMC Included")));
                end;
        end;
        exit(false);
    end;

    var
        JMCFormula: Record "JMC Cost Calculation Detail";
        JMCMetricCaption: Text;
        JMCOperandACaption: Text;
        JMCOperandBCaption: Text;
        JMCFormulaText: Text;
        JMCGuidance: Text;
        JMCNumeric: Boolean;
        JMCShowOperandB: Boolean;
        JMCAllocation: Boolean;
        JMCSourceAvailable: Boolean;
        JMCFixedPersonnelOnly: Boolean;
        JMCLineMethod: Boolean;
        JMCMachineMethod: Boolean;
        JMCAllPersonnelMethod: Boolean;
        JMCEventMachineMethod: Boolean;
        JMCInclusiveStructure: Boolean;
        JMCPayrollDetailsAllowed: Boolean;
        JMCPayrollSourcesHidden: Boolean;
        JMCPayrollSourcesHiddenLbl: Label 'Individual fixed personnel sources require payroll access.', Comment = 'ESP="Los orígenes individuales del personal fijo requieren permiso de nóminas."';
}
