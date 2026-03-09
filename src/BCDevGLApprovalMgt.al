codeunit 88001 "BCDev GL Approval Mgt"
{
    Permissionsetablemode = Insert, Modify, Delete;

    procedure CheckGLAccountApproval(GLAccountNo: Code[20]): Boolean
    var
        GLAccount: Record "G/L Account";
    begin
        GLAccount.SetRange("No.", GLAccountNo);
        if GLAccount.FindFirst() then begin
            // Existing accounts (marked before install) are auto-approved
            if GLAccount."Is Existing Account" then
                exit(true);

            // Check approval status
            case GLAccount."Approval Status" of
                GLAccount."Approval Status"::Approved:
                    exit(true);
                GLAccount."Approval Status"::New,
                GLAccount."Approval Status"::Pending:
                    Error('GL Account %1 requires approval before use. Status: %2',
                        GLAccountNo, GLAccount."Approval Status");
                GLAccount."Approval Status"::Rejected:
                    Error('GL Account %1 has been rejected and cannot be used.', GLAccountNo);
            end;
        end;
        Error('GL Account %1 not found.', GLAccountNo);
    end;

    procedure ApproveGLAccount(GLAccountNo: Code[20]; ApprovedBy: Code[50]; Remarks: Text[250])
    var
        GLAccount: Record "G/L Account";
    begin
        GLAccount.SetRange("No.", GLAccountNo);
        if GLAccount.FindFirst() then begin
            GLAccount."Approval Status" := GLAccount."Approval Status"::Approved;
            GLAccount."Approval Date" := Today;
            GLAccount."Approved By" := ApprovedBy;
            GLAccount."Approval Remarks" := Remarks;
            GLAccount.Modify(true);
        end else
            Error('GL Account %1 not found.', GLAccountNo);
    end;

    procedure RejectGLAccount(GLAccountNo: Code[20]; RejectedBy: Code[50]; Remarks: Text[250])
    var
        GLAccount: Record "G/L Account";
    begin
        GLAccount.SetRange("No.", GLAccountNo);
        if GLAccount.FindFirst() then begin
            GLAccount."Approval Status" := GLAccount."Approval Status"::Rejected;
            GLAccount."Approval Date" := Today;
            GLAccount."Approved By" := RejectedBy;
            GLAccount."Approval Remarks" := Remarks;
            GLAccount.Modify(true);
        end else
            Error('GL Account %1 not found.', GLAccountNo);
    end;

    procedure MarkExistingAccountsApproved()
    var
        GLAccount: Record "G/L Account";
        Count: Integer;
    begin
        Count := 0;
        GLAccount.SetRange("Is Existing Account", false);
        if GLAccount.FindSet() then begin
            repeat
                GLAccount."Approval Status" := GLAccount."Approval Status"::Approved;
                GLAccount."Approval Date" := Today;
                GLAccount."Approval Remarks" := 'Auto-approved: Existing account';
                GLAccount.Modify(false);
                Count += 1;
            until GLAccount.Next() = 0;
            Commit();
        end;
        Message('Marked %1 existing accounts as approved.', Count);
    end;

    procedure SetAccountToPending(GLAccountNo: Code[20])
    var
        GLAccount: Record "G/L Account";
    begin
        GLAccount.SetRange("No.", GLAccountNo);
        if GLAccount.FindFirst() then begin
            GLAccount."Approval Status" := GLAccount."Approval Status"::Pending;
            GLAccount.Modify(true);
        end;
    end;
}
