// ============================================================================
// Table: G/L Account Approval Setup
// Configuration for G/L Account approval workflow
// ============================================================================
table 50002 "G/L Account Approval Setup"
{
    DataClassification = Configuration;
    DataPerCompany = false;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            DataClassification = SystemMetadata;
        }

        field(10; "Enabled"; Boolean)
        {
            DataClassification = Configuration;
            InitValue = true;
        }

        field(20; "New Account Requires Approval"; Boolean)
        {
            DataClassification = Configuration;
            InitValue = true;
        }

        field(30; "Change Requires Approval"; Boolean)
        {
            DataClassification = Configuration;
            InitValue = true;
        }

        field(40; "Max Pending Requests"; Integer)
        {
            DataClassification = Configuration;
            InitValue = 1;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    procedure GetSetup(): Record "G/L Account Approval Setup"
    var
        Setup: Record "G/L Account Approval Setup";
    begin
        Setup.Get('SETUP');
        if not Setup.Get('SETUP') then begin
            Setup.Init();
            Setup."Primary Key" := 'SETUP';
            Setup.Enabled := true;
            Setup."New Account Requires Approval" := true;
            Setup."Change Requires Approval" := true;
            Setup."Max Pending Requests" := 1;
            Setup.Insert(true);
        end;
        exit(Setup);
    end;

    procedure IsEnabled(): Boolean
    var
        Setup: Record "G/L Account Approval Setup";
    begin
        Setup := GetSetup();
        exit(Setup.Enabled);
    end;

    procedure RequiresApproval(RequestType: Enum "GL Acc. Approval Request Type"): Boolean
    var
        Setup: Record "G/L Account Approval Setup";
    begin
        Setup := GetSetup();
        case RequestType of
            RequestType::New:
                exit(Setup."New Account Requires Approval");
            RequestType::Change:
                exit(Setup."Change Requires Approval");
        end;
    end;
}
