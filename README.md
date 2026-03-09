# GL Account Approval

Business Central extension that requires approval for new GL accounts. Existing accounts are released by default. Uses the Blocked field approach to prevent users from posting to unapproved accounts.

## Features

- **Approval Workflow**: New GL accounts require approval before use
- **Default Approval**: Existing accounts are auto-approved (can be marked via action)
- **Approval Status**: Tracks New, Pending, Approved, Rejected states
- **Posting Validation**: Blocks posting to unapproved accounts
- **Approval Tracking**: Records who approved/rejected and when

## Installation

1. Publish the extension to your Business Central container
2. Run the "Mark Existing as Approved" action to approve existing accounts
3. New accounts will require approval before posting

## Usage

### Approving Accounts
1. Open "GL Account Approvals" page
2. Select the account to approve
3. Click "Approve" action
4. Account can now be used in postings

### Rejecting Accounts
1. Open "GL Account Approvals" page  
2. Select the account to reject
3. Click "Reject" action
4. Account cannot be used in postings

### Posting Validation
When users try to post journal lines to unapproved accounts, they will receive an error message:
- "GL Account X requires approval before use. Status: New/Pending"
- "GL Account X has been rejected and cannot be used."

## Page IDs
- GL Account Approvals: 88000
- GL Approval Remarks: 88001

## Table/Field IDs
- Table Extension: 88000 (extends G/L Account)
- Approval Status: 88001
- Approval Date: 88002
- Approved By: 88003
- Approval Remarks: 88004
- Is Existing Account: 88005

## Codeunit IDs
- BCDev GL Approval Mgt: 88001
- BCDev GL Posting Validation: 88002

## Publisher
BC Dev Limited
