codeunit 53182 "JMC Dash Business Line"
{
    Access = Internal;

    var
        NameCache: Dictionary of [Code[20], Text[50]];

    // Business line dimension. It is also the global dimension 1, so the stored
    // "Shortcut/Global Dimension 1 Code" fields hold its values.
    procedure DimensionCode(): Code[20]
    begin
        exit('LINEA');
    end;

    // Events have no dimension: they are always catering.
    procedure EventBusinessLineCode(): Code[20]
    begin
        exit('CATERING');
    end;

    procedure GetName(ValueCode: Code[20]): Text[50]
    var
        DimensionValue: Record "Dimension Value";
        ValueName: Text[50];
    begin
        if ValueCode = '' then
            exit('');
        if NameCache.Get(ValueCode, ValueName) then
            exit(ValueName);
        DimensionValue.SetLoadFields(Name);
        if DimensionValue.Get(DimensionCode(), ValueCode) then
            ValueName := DimensionValue.Name;
        NameCache.Add(ValueCode, ValueName);
        exit(ValueName);
    end;
}
