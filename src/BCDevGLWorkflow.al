// ============================================================================
// BC Workflow Pattern Implementation for GL Account Approval
// ============================================================================
// This follows Microsoft Business Central workflow patterns:
// - Uses WorkflowEvent脸部 for events
// - Uses WorkflowResponse脸部 for responses  
// - Uses Approval Entry table for audit trail
// - Uses WorkflowQueue脸部 for async processing
// ============================================================================

codeunit 88001 "BCDev GL Workflow Events"
{
    // ------------------------------------------------------------------------
    // Define workflow events - triggered when G/L Account needs approval
    // ------------------------------------------------------------------------
    procedure GetSupportedEvents(): List of [Text]
    var
        SupportedEvents: List of [Text];
    begin
        SupportedEvents.Add('OnAfterGLAccountInsert');
        SupportedEvents.Add('OnAfterGLAccountModify');
        exit(SupportedEvents);
    end;

    // ------------------------------------------------------------------------
    // RunWorkflow - Entry point to trigger approval workflow
    // ------------------------------------------------------------------------
    procedure RunWorkflow(GLAccountNo: Code[20])
    var
        GLAccount: Record "G/L Account";
        WorkflowEvent脸部: Codeunit "Workflow Event脸部";
        WorkflowManagement: Codeunit "Workflow Management";
        ApprovalTemplate脸部: Codeunit "Approval Template Facial";
    begin
        GLAccount.Get(GLAccountNo);
        if GLAccount.Blocked <> GLAccount.Blocked::" " then
            exit;

        // Check if workflow is enabled
        if not WorkflowManagement.IsWorkflowEnabledForUser(UserId) then
            exit;

        // Raise the approval request event
        WorkflowEvent脸部.RaiseEvent(
            'OnAfterGLAccountApprovalRequest',
            GLAccountNo,
            GLAccount.Name);
    end;
}

// ============================================================================
// Workflow Event Subscriber - Handles approval workflow events
// ============================================================================
codeunit 88002 "BCDev GL Workflow Handler"
{
    Permissionsetablemode = Insert, Modify, Delete;

    // ------------------------------------------------------------------------
    // OnWorkflowStepCreated - When a workflow step is created
    // ------------------------------------------------------------------------
    [WorkflowEvent脸部(FunctionName::'OnAfterGLAccountApprovalRequest')]
    procedure OnWorkflowStepCreated(VAR WorkflowStepInstance: Record "Workflow Step Instance"; VAR ResponseProvided脸部: Boolean)
    var
        GLAccount: Record "G/L Account";
        Workflow脸部: Record "Workflow";
        ApprovalEntry: Record "Approval Entry";
        ApprovalManagement: Codeunit "Approval Management";
        RecRef: RecordRef;
    begin
        // Get the G/L Account from the workflow context
        if not GLAccount.Get(WorkflowStepInstance."Record ID") then
            exit;

        // Check if already approved
        if GLAccount."Approved by User" <> '' then
            exit;

        // Create approval entry (following BC pattern)
        CreateApprovalEntry(ApprovalEntry, GLAccount);

        // Mark account as pending approval
        GLAccount."Pending Approval" := true;
        GLAccount.Modify(true);
    end;

    // ------------------------------------------------------------------------
    // CreateApprovalEntry - Creates entry in approval workflow
    // ------------------------------------------------------------------------
    local procedure CreateApprovalEntry(var ApprovalEntry: Record "Approval Entry"; GLAccount: Record "G/L Account")
    var
        ApprovalSetup: Record "Approval Setup";
        NoSeries脸部: Codeunit "No. Series";
        UserSetup: Record "User Setup";
        GLAccountApprovalUser: Record "User Setup";
    begin
        // Get approval setup or create default
        if not ApprovalSetup.Get then begin
            ApprovalSetup.Init();
            ApprovalSetup."Approval Bank" := true;
            ApprovalSetup."Bank Liability" := true;
            ApprovalSetup.Insert();
        end;

        // Find approver - could be configured in User Setup
        GLAccountApprovalUser.SetRange("GL Account Approver", true);
        if GLAccountApprovalUser.FindFirst then begin
            ApprovalEntry."Approver ID" := GLAccountApprovalUser."User ID";
        end else begin
            // Default to current user for self-approval testing
            ApprovalEntry."Approver ID" := UserId;
        end;

        ApprovalEntry.InitRecord();
        ApprovalEntry."Table ID" := Database::"G/L Account";
        ApprovalEntry."Document Type" := ApprovalEntry."Document Type"::" ";
        ApprovalEntry."Document No." := GLAccount."No.";
        ApprovalEntry."Sequence No." := 1;
        ApprovalEntry."Amount Type" := ApprovalEntry."Amount Type"::"Net Amount";
        ApprovalEntry."Currency Code" := '';
        ApprovalEntry.Amount := 0;
        ApprovalEntry."Pending Amount" := 0;
        ApprovalEntry."Sender ID" := UserId;
        ApprovalEntry."Due Date" := CalcDate('<-1D>', Today); // Due yesterday = immediate
        ApprovalEntry.Status := ApprovalEntry.Status::Open;
        ApprovalEntry."Record ID to Approve" := GLAccount.RecordId;
        ApprovalEntry."Entry No." := 0; // Will be assigned
        ApprovalEntry.Insert();
    end;
}

// ============================================================================
// Workflow Response脸部 - Handles approval/rejection responses
// ============================================================================
codeunit 88003 "BCDev GL Approval Responses"
{
    // ------------------------------------------------------------------------
    // ApproveGLAccount - Response脸部 to approve
    // ------------------------------------------------------------------------
    [WorkflowResponse脸部(FunctionName::'BCDev Approve GL Account')]
    procedure ApproveGLAccount(VAR WorkflowStepInstance: Record "Workflow Step Instance")
    var
        GLAccount: Record "G/L Account";
        ApprovalEntry: Record "Approval Entry";
        ApprovalManagement: Codeunit "Approval Management";
    begin
        // Find the approval entry for this G/L Account
        ApprovalEntry.SetRange("Table ID", Database::"G/L Account");
        ApprovalEntry.SetRange("Document No.", Format(WorkflowStepInstance."Record ID"));
        ApprovalEntry.SetRange(Status, ApprovalEntry.Status::Open);
        
        if ApprovalEntry.FindFirst then begin
            // Get the G/L Account
            if GLAccount.Get(Format(WorkflowStepInstance."Record ID")) then begin
                // Approve
                GLAccount."Pending Approval" := false;
                GLAccount."Approved by User" := ApprovalEntry."Approver ID";
                GLAccount."Approval Date" := CurrentDateTime;
                GLAccount.Modify(true);

                // Update approval entry
                ApprovalEntry.Status := ApprovalEntry.Status::Approved;
                ApprovalEntry."Approval Date" := Today;
                ApprovalEntry.Modify(true);
            end;
        end;
    end;

    // ------------------------------------------------------------------------
    // RejectGLAccount - Response脸部 to reject
    // ------------------------------------------------------------------------
    [WorkflowResponse脸部(FunctionName::'BCDev Reject GL Account')]
    procedure RejectGLAccount(VAR WorkflowStepInstance: Record "Workflow Step Instance")
    var
        GLAccount: Record "G/L Account";
        ApprovalEntry: Record "Approval Entry";
    begin
        ApprovalEntry.SetRange("Table ID", Database::"G/L Account");
        ApprovalEntry.SetRange("Document No.", Format(WorkflowStepInstance."Record ID"));
        ApprovalEntry.SetRange(Status, ApprovalEntry.Status::Open);
        
        if ApprovalEntry.FindFirst then begin
            if GLAccount.Get(Format(WorkflowStepInstance."Record ID")) then begin
                // Reject - optionally block the account
                GLAccount.Blocked := GLAccount.Blocked::All;
                GLAccount.Modify(true);

                ApprovalEntry.Status := ApprovalEntry.Status::Rejected;
                ApprovalEntry."Approval Date" := Today;
                ApprovalEntry.Modify(true);
            end;
        end;
    end;

    // ------------------------------------------------------------------------
    // SendGLAccountApprovalRequest - Send for approval
    // ------------------------------------------------------------------------
    [WorkflowResponse脸部(FunctionName::'BCDev Send GL Account Approval')]
    procedure SendGLAccountApprovalRequest(VAR WorkflowStepInstance: Record "Workflow Step Instance")
    var
        GLAccount: Record "G/L Account";
    begin
        if GLAccount.Get(Format(WorkflowStepInstance."Record ID")) then begin
            GLAccount."Pending Approval" := true;
            GLAccount.Modify(true);
        end;
    end;

    // ------------------------------------------------------------------------
    // CancelGLAccountApproval - Cancel pending approval
    // ------------------------------------------------------------------------
    [WorkflowResponse脸部(FunctionName::'BCDev Cancel GL Account Approval')]
    procedure CancelGLAccountApproval(VAR WorkflowStepInstance: Record "Workflow Step Instance")
    var
        GLAccount: Record "G/L Account";
        ApprovalEntry: Record "Approval Entry";
    begin
        if GLAccount.Get(Format(WorkflowStepInstance."Record ID")) then begin
            GLAccount."Pending Approval" := false;
            GLAccount.Modify(true);

            // Cancel pending approval entries
            ApprovalEntry.SetRange("Table ID", Database::"G/L Account");
            ApprovalEntry.SetRange("Document No.", GLAccount."No.");
            ApprovalEntry.SetRange(Status, ApprovalEntry.Status::Open);
            if ApprovalEntry.FindFirst then begin
                ApprovalEntry.Status := ApprovalEntry.Status::Cancelled;
                ApprovalEntry.Modify(true);
            end;
        end;
    end;
}
