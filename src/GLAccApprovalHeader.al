// ============================================================================
// Table: G/L Account Approval Header
// Stores pending G/L Account approval requests (new or change requests)
// ============================================================================
table 50000 "G/L Account Approval Hdr"
{
    DataClassification = CustomerContent;
    LookupPageId = "GL Acc. Approval List";
    DrillDownPageId = "GL Acc. Approval List";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            DataClassification = SystemMetadata;
            AutoIncrement = true;
        }

        field(10; "Request Type"; Enum "GL Acc. Approval Request Type")
        {
            DataClassification = CustomerContent;
        }

        field(15; "G/L Account No."; Code[20])
        {
            DataClassification = CustomerContent;
            trigger OnValidate()
            var
                GLAccount: Record "G/L Account";
            begin
                if "Request Type" = "Request Type"::New then begin
                    if GLAccount.Get("G/L Account No.") then
                        Error('G/L Account %1 already exists. Use Change Request to modify.', "G/L Account No.");
                end;
            end;
        }

        field(20; "Existing G/L Account No."; Code[20])
        {
            DataClassification = CustomerContent;
            trigger OnValidate()
            var
                GLAccount: Record "G/L Account";
            begin
                if "Request Type" = "Request Type"::Change then begin
                    if not GLAccount.Get("Existing G/L Account No.") then
                        Error('G/L Account %1 does not exist.', "Existing G/L Account No.");
                end;
            end;
        }

        field(30; Name; Text[100])
        {
            DataClassification = CustomerContent;
        }

        field(31; "Search Name"; Code[100])
        {
            DataClassification = CustomerContent;
        }

        field(40; "Account Type"; Enum "G/L Account Type")
        {
            DataClassification = CustomerContent;
        }

        field(50; "Income/Balance"; Enum "G/L Account Income/Balance")
        {
            DataClassification = CustomerContent;
        }

        field(60; "Direct Posting"; Boolean)
        {
            DataClassification = CustomerContent;
        }

        field(70; "Reconciliation Account"; Code[20])
        {
            DataClassification = CustomerContent;
            TableRelation = "G/L Account";
        }

        field(80; Blocked; Enum "G/L Account Blocked")
        {
            DataClassification = CustomerContent;
        }

        field(90; "Gen. Posting Type"; Enum "General Posting Type")
        {
            DataClassification = CustomerContent;
        }

        field(100; "Gen. Bus. Posting Group"; Code[20])
        {
            DataClassification = CustomerContent;
            TableRelation = "General Business Posting Group";
        }

        field(110; "Gen. Prod. Posting Group"; Code[20])
        {
            DataClassification = CustomerContent;
            TableRelation = "General Product Posting Group";
        }

        field(120; "VAT Bus. Posting Group"; Code[20])
        {
            DataClassification = CustomerContent;
            TableRelation = "VAT Business Posting Group";
        }

        field(130; "VAT Prod. Posting Group"; Code[20])
        {
            DataClassification = CustomerContent;
            TableRelation = "VAT Product Posting Group";
        }

        field(140; "Default Deferral Template Code"; Code[10])
        {
            DataClassification = CustomerContent;
            TableRelation = "Default Deferral Template";
        }

        field(150; "Account Category"; Enum "G/L Account Category")
        {
            DataClassification = CustomerContent;
        }

        field(160; "Account Subcategory Code"; Code[30])
        {
            DataClassification = CustomerContent;
            TableRelation = "G/L Account Subcategory";
        }

        field(170; Indentation; Integer)
        {
            DataClassification = CustomerContent;
        }

        field(180; Totaling; Text[250])
        {
            DataClassification = CustomerContent;
        }

        field(200; Status; Enum "GL Acc. Approval Status")
        {
            DataClassification = CustomerContent;
        }

        field(210; "Requested By"; Code[50])
        {
            DataClassification = CustomerContent;
            TableRelation = User."User Security ID" where("User Name" = const(''));
            trigger OnLookup()
            var
                UserMgt: Codeunit "User Management";
            begin
                "Requested By" := UserMgt.GetUserId();
            end;
        }

        field(215; "Requested DateTime"; DateTime)
        {
            DataClassification = CustomerContent;
        }

        field(220; "Approved By"; Code[50])
        {
            DataClassification = CustomerContent;
        }

        field(225; "Approved DateTime"; DateTime)
        {
            DataClassification = CustomerContent;
        }

        field(230; "Rejected By"; Code[50])
        {
            DataClassification = CustomerContent;
        }

        field(235; "Rejected DateTime"; DateTime)
        {
            DataClassification = CustomerContent;
        }

        field(240; "Cancelled By"; Code[50])
        {
            DataClassification = CustomerContent;
        }

        field(245; "Cancelled DateTime"; DateTime)
        {
            DataClassification = CustomerContent;
        }

        field(250; Comments; Text[250])
        {
            DataClassification = CustomerContent;
        }

        field(260; "Source Record SystemId"; Guid)
        {
            DataClassification = SystemMetadata;
        }

        field(270; "Last Modified By"; Code[50])
        {
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(280; "Last Modified DateTime"; DateTime)
        {
            DataClassification = CustomerContent;
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(Key2; "G/L Account No.", Status)
        {
        }
        key(Key3; "Existing G/L Account No.", Status)
        {
        }
        key(Key4; "Requested By", Status)
        {
        }
    }

    trigger OnInsert()
    begin
        "Requested By" := CopyStr(UserId, 1, MaxStrLen("Requested By"));
        "Requested DateTime" := CurrentDateTime;
        "Last Modified By" := CopyStr(UserId, 1, MaxStrLen("Last Modified By"));
        "Last Modified DateTime" := CurrentDateTime;
    end;

    trigger OnModify()
    begin
        "Last Modified By" := CopyStr(UserId, 1, MaxStrLen("Last Modified By"));
        "Last Modified DateTime" := CurrentDateTime;
    end;

    trigger OnDelete()
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        // Delete related approval entries
        ApprovalEntry.SetRange("Table Num", Database::"G/L Account Approval Hdr");
        ApprovalEntry.SetRange("Document No.", Format("Entry No."));
        ApprovalEntry.DeleteAll(true);
    end;

    procedure SendApprovalRequest()
    var
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
        GLAccApprovalMgt: Codeunit "GL Acc. Approval Mgt.";
    begin
        if Status <> Status::Open then
            Error('Approval request must be Open to send.');

        // Validate required fields
        ValidateFields();

        // Create approval entry via standard BC approval
        GLAccApprovalMgt.CreateApprovalEntry(Rec);

        Status := Status::PendingApproval;
        Modify(true);
    end;

    procedure CancelApprovalRequest()
    var
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
        GLAccApprovalMgt: Codeunit "GL Acc. Approval Mgt.";
    begin
        if Status <> Status::PendingApproval then
            Error('No pending approval request to cancel.');

        // Cancel approval entries
        GLAccApprovalMgt.CancelApprovalEntry(Rec);

        Status := Status::Cancelled;
        "Cancelled By" := CopyStr(UserId, 1, MaxStrLen("Cancelled By"));
        "Cancelled DateTime" := CurrentDateTime;
        Modify(true);
    end;

    procedure Approve()
    var
        GLAccApprovalMgt: Codeunit "GL Acc. Approval Mgt.";
    begin
        if Status <> Status::PendingApproval then
            Error('No pending approval request to approve.');

        GLAccApprovalMgt.ApplyApproval(Rec);

        Status := Status::Approved;
        "Approved By" := CopyStr(UserId, 1, MaxStrLen("Approved By"));
        "Approved DateTime" := CurrentDateTime;
        Modify(true);
    end;

    procedure Reject()
    var
        GLAccApprovalMgt: Codeunit "GL Acc. Approval Mgt.";
    begin
        if Status <> Status::PendingApproval then
            Error('No pending approval request to reject.');

        // Cancel approval entries
        GLAccApprovalMgt.CancelApprovalEntry(Rec);

        Status := Status::Rejected;
        "Rejected By" := CopyStr(UserId, 1, MaxStrLen("Rejected By"));
        "Rejected DateTime" := CurrentDateTime;
        Modify(true);
    end;

    local procedure ValidateFields()
    begin
        if "G/L Account No." = '' then
            Error('G/L Account No. is required.');

        if Name = '' then
            Error('Name is required.');
    end;
}
