// ============================================================================
// GL Account Approval Entries Page - Shows all approval requests
// ============================================================================
page 88000 "BCDev GL Approval Entries"
{
    ApplicationArea = All;
    Caption = 'G/L Account Approval Entries';
    PageType = List;
    SourceTable = "Approval Entry";
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field("Table ID"; Rec."Table ID")
                {
                    ApplicationArea = All;
                    Visible = false;
                }
                field("Document Type"; Rec."Document Type")
                {
                    ApplicationArea = All;
                }
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = All;
                }
                field("Sequence No."; Rec."Sequence No.")
                {
                    ApplicationArea = All;
                }
                field("Sender ID"; Rec."Sender ID")
                {
                    ApplicationArea = All;
                }
                field("Approver ID"; Rec."Approver ID")
                {
                    ApplicationArea = All;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                }
                field("Due Date"; Rec."Due Date")
                {
                    ApplicationArea = All;
                }
                field("Approval Date"; Rec."Approval Date")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Approve)
            {
                ApplicationArea = All;
                Caption = 'Approve';
                Image = Approve;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    ApprovalEntry: Record "Approval Entry";
                    GLAccount: Record "G/L Account";
                begin
                    ApprovalEntry := Rec;
                    if ApprovalEntry.Status = ApprovalEntry.Status::Open then begin
                        ApprovalEntry.Status := ApprovalEntry.Status::Approved;
                        ApprovalEntry."Approval Date" := Today;
                        ApprovalEntry.Modify(true);

                        // Update G/L Account
                        if GLAccount.Get(ApprovalEntry."Document No.") then begin
                            GLAccount."Pending Approval" := false;
                            GLAccount."Approved by User" := ApprovalEntry."Approver ID";
                            GLAccount."Approval Date" := CurrentDateTime;
                            GLAccount.Modify(true);
                        end;

                        Rec := ApprovalEntry;
                    end;
                end;
            }
            action(Reject)
            {
                ApplicationArea = All;
                Caption = 'Reject';
                Image = Reject;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    ApprovalEntry: Record "Approval Entry";
                    GLAccount: Record "G/L Account";
                begin
                    ApprovalEntry := Rec;
                    if ApprovalEntry.Status = ApprovalEntry.Status::Open then begin
                        ApprovalEntry.Status := ApprovalEntry.Status::Rejected;
                        ApprovalEntry."Approval Date" := Today;
                        ApprovalEntry.Modify(true);

                        // Update G/L Account - optionally block
                        if GLAccount.Get(ApprovalEntry."Document No.") then begin
                            GLAccount."Pending Approval" := false;
                            GLAccount.Blocked := GLAccount.Blocked::All;
                            GLAccount.Modify(true);
                        end;

                        Rec := ApprovalEntry;
                    end;
                end
            }
            action(Delegate)
            {
                ApplicationArea = All;
                Caption = 'Delegate';
                Image = Delegate;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    ApprovalEntry: Record "Approval Entry";
                    UserSetup: Record "User Setup";
                begin
                    ApprovalEntry := Rec;
                    if ApprovalEntry.Status = ApprovalEntry.Status::Open then begin
                        // Delegate to next approver or manager
                        if UserSetup.Get(ApprovalEntry."Approver ID") then begin
                            if UserSetup."Approver ID" <> '' then begin
                                ApprovalEntry."Approver ID" := UserSetup."Approver ID";
                                ApprovalEntry.Modify(true);
                                Rec := ApprovalEntry;
                            end;
                        end;
                    end;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange("Table ID", Database::"G/L Account");
        Rec.SetCurrentKey("Due Date");
    end;
}

// ============================================================================
// G/L Account Card - Enhanced with Approval Information
// ============================================================================
page 88001 "BCDev GL Account Card Ext"
{
    ApplicationArea = All;
    Caption = 'G/L Account Card';
    PageType = Card;
    SourceTable = "G/L Account";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                }
                field("Account Category"; Rec."Account Category")
                {
                    ApplicationArea = All;
                }
                field("Account Type"; Rec."Account Type")
                {
                    ApplicationArea = All;
                }
                field(Blocked; Rec.Blocked)
                {
                    ApplicationArea = All;
                }
            }
            group(Approval)
            {
                field("Pending Approval"; Rec."Pending Approval")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Approved by User"; Rec."Approved by User")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Approval Date"; Rec."Approval Date")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RequestApproval)
            {
                ApplicationArea = All;
                Caption = 'Request Approval';
                Image = SendApprovalRequest;
                Promoted = true;
                PromotedCategory = Process;
                Visible = not Rec."Pending Approval";

                trigger OnAction()
                begin
                    Rec."Pending Approval" := true;
                    Rec.Modify(true);
                    Message('Approval request sent for G/L Account %1', Rec."No.");
                end;
            }
            action(CancelApproval)
            {
                ApplicationArea = All;
                Caption = 'Cancel Approval Request';
                Image = CancelApprovalRequest;
                Promoted = true;
                PromotedCategory = Process;
                Visible = Rec."Pending Approval";

                trigger OnAction()
                begin
                    Rec."Pending Approval" := false;
                    Rec.Modify(true);
                    Message('Approval request cancelled for G/L Account %1', Rec."No.");
                end;
            }
        }
    }
}
