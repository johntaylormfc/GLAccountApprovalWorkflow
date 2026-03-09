codeunit 88002 "BCDev GL Posting Validation"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", 'OnAfterGLPostLine', '', true, true)]
    procedure OnAfterGLPostLine(var GenJournalLine: Record "Gen. Journal Line"; GLEntryGainLoss: Record "G/L Entry")
    begin
        // This runs after posting - we can add validation here if needed
    end;

    [EventSubscriber(ObjectType::Table, Database::"Gen. Journal Line", 'OnBeforePostGLEntry', '', true, true)]
    procedure OnBeforePostGLEntry(var GenJournalLine: Record "Gen. Journal Line"; var GLEntry: Record "G/L Entry"; var BalGLEntry: Record "G/L Entry"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line")
    var
        GLApprovalMgt: Codeunit "BCDev GL Approval Mgt";
    begin
        // Check G/L Account on debit side
        if GenJournalLine."Bal. Account Type" = GenJournalLine."Bal. Account Type"::"G/L Account" then
            if GenJournalLine."Bal. Account No." <> '' then
                GLApprovalMgt.CheckGLAccountApproval(GenJournalLine."Bal. Account No.");

        // Check G/L Account on balance side (for direct postings)
        if GenJournalLine."Account Type" = GenJournalLine."Account Type"::"G/L Account" then
            if GenJournalLine."Account No." <> '' then
                GLApprovalMgt.CheckGLAccountApproval(GenJournalLine."Account No.");
    end;
}
