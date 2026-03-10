// ============================================================================
// Page Extension: G/L Account Card - Add Approval Status
// ============================================================================
pageextension 50010 "GL Account Card Ext" extends "G/L Account Card"
{
    layout
    {
        addlast(General)
        {
            group(Approval)
            {
                Caption = 'Approval';
                
                field("Approval Status"; Rec."Approval Status")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Pending Approval Exists"; PendingApprovalExists)
                {
                    ApplicationArea = All;
                    Editable = false;
                    Caption = 'Pending Approval Exists';
                }
            }
        }
    }

    actions
    {
        addfirst(Process)
        {
            action("Create Change Request")
            {
                ApplicationArea = All;
                Caption = 'Create Change Request';
                Image = CreateDocument;
                Promoted = true;
                PromotedCategory = Process;
                RunObject = page "GL Acc. Approval Card";
                RunPageMode = Create;
                Visible = true;
                
                trigger OnAction()
                var
                    GLAccApprovalMgt: Codeunit "GL Acc. Approval Mgt.";
                begin
                    GLAccApprovalMgt.CreateChangeRequest(Rec."No.");
                    Message('Change request created. Please review and send for approval.');
                end;
            }
            action("View Approval Requests")
            {
                ApplicationArea = All;
                Caption = 'View Approval Requests';
                Image = List;
                Promoted = true;
                PromotedCategory = Process;
                
                trigger OnAction()
                var
                    ApprovalHeader: Record "G/L Account Approval Hdr";
                begin
                    ApprovalHeader.SetRange("G/L Account No.", Rec."No.");
                    ApprovalHeader.SetRange("Existing G/L Account No.", Rec."No.");
                    if ApprovalHeader.FindSet() then begin
                        Page.Run(Page::"GL Acc. Approval List", ApprovalHeader);
                    end else begin
                        Message('No approval requests found for this G/L Account.');
                    end;
                end;
            }
        }
    }

    var
        PendingApprovalExists: Boolean;

    trigger OnOpenPage()
    begin
        UpdatePendingApprovalStatus();
    end;

    trigger OnAfterGetRecord()
    begin
        UpdatePendingApprovalStatus();
    end;

    local procedure UpdatePendingApprovalStatus()
    var
        ApprovalHeader: Record "G/L Account Approval Hdr";
    begin
        ApprovalHeader.SetRange("G/L Account No.", Rec."No.");
        ApprovalHeader.SetRange("Existing G/L Account No.", Rec."No.");
        ApprovalHeader.SetRange(Status, ApprovalHeader.Status::PendingApproval);
        PendingApprovalExists := not ApprovalHeader.IsEmpty();
    end;
}
