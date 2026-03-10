// ============================================================================
// Table Extension: G/L Account - Add Approval Fields
// ============================================================================
tableextension 50010 "GL Account Approval Ext" extends "G/L Account"
{
    fields
    {
        field(50000; "Approval Status"; Enum "GL Acc. Approval Status")
        {
            ApplicationArea = All;
            DataClassification = CustomerContent;
            Editable = false;
            CalcFormula = lookup("G/L Account Approval Hdr".Status 
                where("G/L Account No." = field("No."),
                      "Existing G/L Account No." = field("No.")));
        }
    }
}
