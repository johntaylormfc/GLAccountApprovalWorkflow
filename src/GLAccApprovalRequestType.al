// ============================================================================
// G/L Account Approval Request Type Enum
// ============================================================================
enum 50000 "GL Acc. Approval Request Type"
{
    Extensible = true;

    value(0; New)
    {
        Caption = 'New';
    }
    value(1; Change)
    {
        Caption = 'Change';
    }
}
