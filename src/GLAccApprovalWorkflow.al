// ============================================================================
// Codeunit: G/L Account Approval Workflow Events
// Handles workflow events for G/L Account approvals
// ============================================================================
codeunit 50001 "GL Acc. Approval Workflow"
{
    // Register workflow event
    procedure RegisterWorkflowEvents()
    var
        WorkflowEventHandling: Codeunit "Workflow Event Handling";
    begin
        // Register approval request event
        WorkflowEventHandling.AddEvent(
            RunWorkflowOnAfterGLAccountApprovalRequestCode(),
            Database::"G/L Account Approval Hdr",
            'OnAfterGLAccountApprovalRequest',
            'When a G/L Account approval request is submitted',
            'GROUPHANDLING');
    end;

    // Unregister workflow events
    procedure UnregisterWorkflowEvents()
    var
        WorkflowEventHandling: Codeunit "Workflow Event Handling";
    begin
        WorkflowEventHandling.RemoveEvent(RunWorkflowOnAfterGLAccountApprovalRequestCode());
    end;

    // Event code for approval request
    procedure RunWorkflowOnAfterGLAccountApprovalRequestCode(): Code[128]
    begin
        exit('RunWorkflowOnAfterGLAccountApprovalRequest');
    end;

    // Check if workflow is enabled
    procedure IsWorkflowEnabled(TableID: Integer): Boolean
    var
        WorkflowManagement: Codeunit "Workflow Management";
    begin
        exit(WorkflowManagement.IsWorkflowEnabledForUser(UserId));
    end;
}
