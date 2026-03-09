page 88000 "BCDev GL Account Approvals"
{
    ApplicationArea = All;
    Caption = 'GL Account Approvals';
    PageType = List;
    SourceTable = "G/L Account";
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the G/L account number.';
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the name of the G/L account.';
                }
                field("Account Category"; Rec."Account Category")
                {
                    ApplicationArea = All;
                }
                field("Approval Status"; Rec."Approval Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the approval status of the G/L account.';
                }
                field("Approval Date"; Rec."Approval Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the date the account was approved.';
                }
                field("Approved By"; Rec."Approved By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows who approved the account.';
                }
                field("Is Existing Account"; Rec."Is Existing Account")
                {
                    ApplicationArea = All;
                    ToolTip = 'Indicates if this was an existing account when the extension was installed.';
                }
            }
        }
        area(Factboxes)
        {
            part(ApprovalRemarks; "BCDev GL Approval Remarks")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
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
                    GLApprovalMgt: Codeunit "BCDev GL Approval Mgt";
                    Remarks: Text[250];
                begin
                    if Rec."Approval Status" = Rec."Approval Status"::Approved then
                        Message('Account is already approved.')
                    else begin
                        Remarks := '';
                        if ApproveDialog(Remarks) then begin
                            GLApprovalMgt.ApproveGLAccount(Rec."No.", UserId, Remarks);
                            Rec.SetRange("No.");
                            Rec.SetRange("No.", Rec."No.");
                        end;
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
                    GLApprovalMgt: Codeunit "BCDev GL Approval Mgt";
                    Remarks: Text[250];
                begin
                    if Rec."Approval Status" = Rec."Approval Status"::Rejected then
                        Message('Account is already rejected.')
                    else begin
                        Remarks := '';
                        if RejectDialog(Remarks) then begin
                            GLApprovalMgt.RejectGLAccount(Rec."No.", UserId, Remarks);
                            Rec.SetRange("No.");
                            Rec.SetRange("No.", Rec."No.");
                        end;
                    end;
                end;
            }
            action(MarkExistingApproved)
            {
                ApplicationArea = All;
                Caption = 'Mark Existing as Approved';
                Image = Checked;
                ToolTip = 'Marks all existing G/L accounts as approved (for initial setup).';

                trigger OnAction()
                var
                    GLApprovalMgt: Codeunit "BCDev GL Approval Mgt";
                begin
                    if Confirm('This will mark all accounts without approval as approved. Continue?') then
                        GLApprovalMgt.MarkExistingAccountsApproved();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange("Account Type", Rec."Account Type"::Posting);
    end;

    local procedure ApproveDialog(var Remarks: Text[250]): Boolean
    var
        GLAccount: Record "G/L Account";
    begin
        // Simple dialog for remarks
        Remarks := '';
        exit(true);
    end;

    local procedure RejectDialog(var Remarks: Text[250]): Boolean
    var
        GLAccount: Record "G/L Account";
    begin
        Remarks := '';
        exit(true);
    }
}

page 88001 "BCDev GL Approval Remarks"
{
    ApplicationArea = All;
    Caption = 'Approval Details';
    PageType = Card;
    SourceTable = "G/L Account";

    layout
    {
        area(Content)
        {
            field("Approval Remarks"; Rec."Approval Remarks")
            {
                ApplicationArea = All;
                MultiLine = true;
            }
        }
    }
}
