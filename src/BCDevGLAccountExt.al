tableextension 88000 "BCDev GL Account Ext" extends "G/L Account"
{
    fields
    {
        field(88001; "Pending Approval"; Boolean)
        {
            DataClassification = CustomerContent;
        }
        field(88002; "Approved by User"; Code[50])
        {
            DataClassification = CustomerContent;
            TableRelation = "User Setup";
        }
        field(88003; "Approval Date"; DateTime)
        {
            DataClassification = CustomerContent;
        }
        field(88004; "Last Modified By User"; Code[50])
        {
            DataClassification = CustomerContent;
            TableRelation = "User Setup";
        }
    }

    trigger OnInsert()
    begin
        "Last Modified By User" := UserId;
    end;

    trigger OnModify()
    begin
        "Last Modified By User" := UserId;
    end;
}
