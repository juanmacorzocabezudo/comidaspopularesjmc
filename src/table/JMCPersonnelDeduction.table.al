table 53107 "JMC Personnel Deduction"
{
    Caption = 'Fixed Personnel Deductions', Comment = 'ESP="Descuentos de personal fijo"';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "JMC Model Code"; Code[20])
        {
            Caption = 'Model Code', Comment = 'ESP="Código modelo"';
            TableRelation = "JMC Cost Model"."JMC Code";
            NotBlank = true;
        }
        field(2; "JMC Resource No."; Code[20])
        {
            Caption = 'Resource No.', Comment = 'ESP="Nº recurso"';
            ToolTip = 'Specifies the fixed personnel resource associated with the deduction.', Comment = 'ESP="Especifica el recurso de personal fijo asociado al descuento."';
            TableRelation = Resource."No." where(Type = const(Person), "JMC Cost Type" = const(Fixed));
            NotBlank = true;

            trigger OnValidate()
            begin
                ValidateResource();
            end;
        }
        field(3; "JMC Annual Amount"; Decimal)
        {
            Caption = 'Annual Deduction', Comment = 'ESP="Descuento anual"';
            ToolTip = 'Specifies the amount deducted in full from fixed personnel cost, regardless of the calculation period.', Comment = 'ESP="Especifica el importe que se descuenta íntegramente del coste fijo de personal, con independencia del periodo del cálculo."';
            MinValue = 0;
            DecimalPlaces = 2 : 2;
        }
        field(4; "JMC Resource Name"; Text[100])
        {
            Caption = 'Resource Name', Comment = 'ESP="Nombre recurso"';
            FieldClass = FlowField;
            CalcFormula = lookup(Resource.Name where("No." = field("JMC Resource No.")));
            Editable = false;
        }
    }

    keys
    {
        key(PK; "JMC Model Code", "JMC Resource No.")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        TestField("JMC Model Code");
        TestField("JMC Resource No.");
        ValidateResource();
        ValidateAmount();
        InvalidateModel("JMC Model Code");
    end;

    trigger OnModify()
    begin
        ValidateResource();
        ValidateAmount();
        if "JMC Annual Amount" <> xRec."JMC Annual Amount" then
            InvalidateModel("JMC Model Code");
    end;

    trigger OnDelete()
    begin
        InvalidateModel("JMC Model Code");
    end;

    trigger OnRename()
    begin
        TestField("JMC Model Code", xRec."JMC Model Code");
        TestField("JMC Resource No.");
        ValidateResource();
        InvalidateModel("JMC Model Code");
    end;

    local procedure ValidateResource()
    var
        jmcResource: Record Resource;
    begin
        if "JMC Resource No." = '' then
            exit;
        jmcResource.Get("JMC Resource No.");
        jmcResource.TestField(Type, jmcResource.Type::Person);
        jmcResource.TestField("JMC Cost Type", jmcResource."JMC Cost Type"::Fixed);
    end;

    local procedure ValidateAmount()
    begin
        if "JMC Annual Amount" < 0 then
            FieldError("JMC Annual Amount");
    end;

    local procedure InvalidateModel(jmcModelCode: Code[20])
    var
        jmcModel: Record "JMC Cost Model";
    begin
        jmcModel.Get(jmcModelCode);
        if jmcModel."JMC Calculation Current" or jmcModel."JMC Personnel Sources Ready" then begin
            jmcModel."JMC Calculation Current" := false;
            jmcModel."JMC Personnel Sources Ready" := false;
            jmcModel.Modify(false);
        end;
    end;
}
