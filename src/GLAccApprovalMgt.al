// ============================================================================
// Codeunit: G/L Account Approval Management
// Handles approval workflow integration with standard BC approval framework
// ============================================================================
codeunit 50000 "GL Acc. Approval Mgt"
{
    TableNo = "G/L Account Approval Hdr";

    trigger OnRun()
    begin
    end;

    procedure CreateApprovalEntry(var ApprovalHeader: Record "G/L Account Approval Hdr")
    var
        ApprovalEntry: Record "Approval Entry";
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
        RecRef: RecordRef;
        DocType: Option " ","Quote","Order","Invoice","Credit Memo","Blanket Order","Return Order","Purchase Quote","Purchase Order","Purchase Invoice","Purchase Credit Memo","Purchase Blanket Order","Purchase Return Order","Journal","Gen. Journal","Payment","Finance Charge Memo","Reminder","Sales Prepmt. Exp.","Purch. Prepmt. Exp.";
    begin
        RecRef.GetTable(ApprovalHeader);

        // Create approval entry using standard BC approval
        ApprovalEntry.Init();
        ApprovalEntry."Table ID" := Database::"G/L Account Approval Hdr";
        ApprovalEntry."Document No." := Format(ApprovalHeader."Entry No.");
        ApprovalEntry."Document Type" := DocType::" ";
        ApprovalEntry."Sequence No." := 1;
        ApprovalEntry."Sender ID" := ApprovalHeader."Requested By";
        ApprovalEntry."Approver ID" := ApprovalHeader."Requested By"; // Will be replaced by approval workflow
        ApprovalEntry."Approval Date" := Today;
        ApprovalEntry."Due Date" := CalcDueDate();
        ApprovalEntry.Status := ApprovalEntry.Status::Open;
        ApprovalEntry."Amount (LCY)" := 0;
        ApprovalEntry."Currency Code" := '';
        ApprovalEntry."Company Name" := CompanyName();

        ApprovalEntry.Insert(true);

        // Send approval request notification
        ApprovalsMgmt.SendApprovalRequest(RecRef);
    end;

    procedure CancelApprovalEntry(var ApprovalHeader: Record "G/L Account Approval Hdr")
    var
        ApprovalEntry: Record "Approval Entry";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(ApprovalHeader);

        ApprovalEntry.SetRange("Table ID", Database::"G/L Account Approval Hdr");
        ApprovalEntry.SetRange("Document No.", Format(ApprovalHeader."Entry No."));
        ApprovalEntry.SetRange(Status, ApprovalEntry.Status::Open);
        if ApprovalEntry.FindSet(true) then
            repeat
                ApprovalEntry.Status := ApprovalEntry.Status::Cancelled;
                ApprovalEntry.Modify(true);
            until ApprovalEntry.Next = 0;

        // Send cancellation notification
        ApprovalsMgmt.CancelApprovalRequest(RecRef, false);
    end;

    procedure ApplyApproval(var ApprovalHeader: Record "G/L Account Approval Hdr")
    var
        GLAccount: Record "G/L Account";
        ApprovalEntry: Record "Approval Entry";
    begin
        // Update approval entries to Approved
        ApprovalEntry.SetRange("Table ID", Database::"G/L Account Approval Hdr");
        ApprovalEntry.SetRange("Document No.", Format(ApprovalHeader."Entry No."));
        ApprovalEntry.SetRange(Status, ApprovalEntry.Status::Open);
        if ApprovalEntry.FindSet(true) then
            repeat
                ApprovalEntry.Status := ApprovalEntry.Status::Approved;
                ApprovalEntry."Approved By" := ApprovalHeader."Approved By";
                ApprovalEntry."Approval Date" := Today;
                ApprovalEntry.Modify(true);
            until ApprovalEntry.Next = 0;

        case ApprovalHeader."Request Type" of
            ApprovalHeader."Request Type"::New:
                ApplyNewAccount(ApprovalHeader);
            ApprovalHeader."Request Type"::Change:
                ApplyChangeAccount(ApprovalHeader);
        end;
    end;

    local procedure ApplyNewAccount(ApprovalHeader: Record "G/L Account Approval Hdr")
    var
        GLAccount: Record "G/L Account";
    begin
        GLAccount.Init();
        GLAccount."No." := ApprovalHeader."G/L Account No.";
        GLAccount.Name := ApprovalHeader.Name;
        GLAccount."Search Name" := ApprovalHeader."Search Name";
        GLAccount."Account Type" := ApprovalHeader."Account Type";
        GLAccount."Income/Balance" := ApprovalHeader."Income/Balance";
        GLAccount."Direct Posting" := ApprovalHeader."Direct Posting";
        GLAccount."Reconciliation Account" := ApprovalHeader."Reconciliation Account";
        GLAccount.Blocked := ApprovalHeader.Blocked;
        GLAccount."Gen. Posting Type" := ApprovalHeader."Gen. Posting Type";
        GLAccount."Gen. Bus. Posting Group" := ApprovalHeader."Gen. Bus. Posting Group";
        GLAccount."Gen. Prod. Posting Group" := ApprovalHeader."Gen. Prod. Posting Group";
        GLAccount."VAT Bus. Posting Group" := ApprovalHeader."VAT Bus. Posting Group";
        GLAccount."VAT Prod. Posting Group" := ApprovalHeader."VAT Prod. Posting Group";
        GLAccount."Default Deferral Template Code" := ApprovalHeader."Default Deferral Template Code";
        GLAccount."Account Category" := ApprovalHeader."Account Category";
        GLAccount."Account Subcategory Code" := ApprovalHeader."Account Subcategory Code";
        GLAccount.Indentation := ApprovalHeader.Indentation;
        GLAccount.Totaling := ApprovalHeader.Totaling;

        GLAccount.Insert(true);
    end;

    local procedure ApplyChangeAccount(ApprovalHeader: Record "G/L Account Approval Hdr")
    var
        GLAccount: Record "G/L Account";
    begin
        if not GLAccount.Get(ApprovalHeader."Existing G/L Account No.") then
            Error('G/L Account %1 not found.', ApprovalHeader."Existing G/L Account No.");

        GLAccount.Name := ApprovalHeader.Name;
        GLAccount."Search Name" := ApprovalHeader."Search Name";
        GLAccount."Account Type" := ApprovalHeader."Account Type";
        GLAccount."Income/Balance" := ApprovalHeader."Income/Balance";
        GLAccount."Direct Posting" := ApprovalHeader."Direct Posting";
        GLAccount."Reconciliation Account" := ApprovalHeader."Reconciliation Account";
        GLAccount.Blocked := ApprovalHeader.Blocked;
        GLAccount."Gen. Posting Type" := ApprovalHeader."Gen. Posting Type";
        GLAccount."Gen. Bus. Posting Group" := ApprovalHeader."Gen. Bus. Posting Group";
        GLAccount."Gen. Prod. Posting Group" := ApprovalHeader."Gen. Prod. Posting Group";
        GLAccount."VAT Bus. Posting Group" := ApprovalHeader."VAT Bus. Posting Group";
        GLAccount."VAT Prod. Posting Group" := ApprovalHeader."VAT Prod. Posting Group";
        GLAccount."Default Deferral Template Code" := ApprovalHeader."Default Deferral Template Code";
        GLAccount."Account Category" := ApprovalHeader."Account Category";
        GLAccount."Account Subcategory Code" := ApprovalHeader."Account Subcategory Code";
        GLAccount.Indentation := ApprovalHeader.Indentation;
        GLAccount.Totaling := ApprovalHeader.Totaling;

        GLAccount.Modify(true);
    end;

    local procedure CalcDueDate(): Date
    var
        ApprovalSetup: Record "Approval Setup";
    begin
        if ApprovalSetup.Get() then
            exit(Today + ApprovalSetup."Approval Due Date Limit");
        exit(Today + 7);
    end;

    procedure CreateChangeRequest(GLAccountNo: Code[20])
    var
        GLAccount: Record "G/L Account";
        ApprovalHeader: Record "G/L Account Approval Hdr";
        ApprovalSetup: Record "G/L Account Approval Setup";
    begin
        ApprovalSetup.GetSetup();

        if not ApprovalSetup.RequiresApproval(ApprovalHeader."Request Type"::Change) then
            Error('Change approval is not required.');

        // Check for existing pending request
        ApprovalHeader.SetRange("Existing G/L Account No.", GLAccountNo);
        ApprovalHeader.SetRange(Status, ApprovalHeader.Status::PendingApproval);
        if ApprovalHeader.FindFirst() then
            Error('A pending approval request already exists for G/L Account %1.', GLAccountNo);

        if not GLAccount.Get(GLAccountNo) then
            Error('G/L Account %1 not found.', GLAccountNo);

        // Create change request from current values
        ApprovalHeader.Init();
        ApprovalHeader."Request Type" := ApprovalHeader."Request Type"::Change;
        ApprovalHeader."Existing G/L Account No." := GLAccountNo;
        ApprovalHeader."G/L Account No." := GLAccountNo;
        ApprovalHeader.Name := GLAccount.Name;
        ApprovalHeader."Search Name" := GLAccount."Search Name";
        ApprovalHeader."Account Type" := GLAccount."Account Type";
        ApprovalHeader."Income/Balance" := GLAccount."Income/Balance";
        ApprovalHeader."Direct Posting" := GLAccount."Direct Posting";
        ApprovalHeader."Reconciliation Account" := GLAccount."Reconciliation Account";
        ApprovalHeader.Blocked := GLAccount.Blocked;
        ApprovalHeader."Gen. Posting Type" := GLAccount."Gen. Posting Type";
        ApprovalHeader."Gen. Bus. Posting Group" := GLAccount."Gen. Bus. Posting Group";
        ApprovalHeader."Gen. Prod. Posting Group" := GLAccount."Gen. Prod. Posting Group";
        ApprovalHeader."VAT Bus. Posting Group" := GLAccount."VAT Bus. Posting Group";
        ApprovalHeader."VAT Prod. Posting Group" := GLAccount."VAT Prod. Posting Group";
        ApprovalHeader."Default Deferral Template Code" := GLAccount."Default Deferral Template Code";
        ApprovalHeader."Account Category" := GLAccount."Account Category";
        ApprovalHeader."Account Subcategory Code" := GLAccount."Account Subcategory Code";
        ApprovalHeader.Indentation := GLAccount.Indentation;
        ApprovalHeader.Totaling := GLAccount.Totaling;
        ApprovalHeader.Status := ApprovalHeader.Status::Open;
        ApprovalHeader.Insert(true);
    end;

    procedure HasPendingApproval(GLAccountNo: Code[20]): Boolean
    var
        ApprovalHeader: Record "G/L Account Approval Hdr";
    begin
        ApprovalHeader.SetRange("G/L Account No.", GLAccountNo);
        ApprovalHeader.SetRange(Status, ApprovalHeader.Status::PendingApproval);
        exit(ApprovalHeader.Count > 0);
    end;
}
