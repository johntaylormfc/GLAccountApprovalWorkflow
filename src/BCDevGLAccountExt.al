tableextension 88000 "BCDev GL Account Ext" extends "G/L Account"
{
    fields
    {
        field(88001; "Approval Status"; Option)
        {
            DataClassification = CustomerContent;
            OptionMembers = New,Pending,Approved,Rejected;
            OptionCaption = 'New,Pending,Approved,Rejected';
        }
        field(88002; "Approval Date"; Date)
        {
            DataClassification = CustomerContent;
        }
        field(88003; "Approved By"; Code[50])
        {
            DataClassification = CustomerContent;
            TableRelation = "User Setup";
        }
        field(88004; "Approval Remarks"; Text[250])
        {
            DataClassification = CustomerContent;
        }
        field(88005; "Is Existing Account"; Boolean)
        {
            DataClassification = SystemMetadata;
            InitValue = true;
        }
    }

    trigger OnInsert()
    begin
        "Is Existing Account" := false;
        "Approval Status" := "Approval Status"::New;
    end;
}
