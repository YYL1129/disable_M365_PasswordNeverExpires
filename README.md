# Microsoft 365 PasswordNeverExpires Daily Check

This repo contains a public-safe PowerShell setup to check whether one Microsoft 365 user has:

- `RequireChangePasswordNextLogin = NO`
- `PasswordNeverExpires = YES`

All sample email addresses are anonymised as:

```text
abc@abc.com.my
```

## Privacy Notice

Do not commit real company emails, tenant IDs, app IDs, certificate thumbprints, passwords, logs, or screenshots.

Use placeholders in public documentation.

Recommended placeholders:

| Real value | Public placeholder |
|---|---|
| User email | `abc@abc.com.my` |
| Tenant ID | `<TENANT_ID>` |
| Client ID | `<CLIENT_ID>` |
| Certificate thumbprint | `<CERTIFICATE_THUMBPRINT>` |
| Server path | `C:\M365PasswordCheck` |

## Why App-Only Login Is Used

For a server that runs 24 hours, do not rely on browser login:

```powershell
Connect-MgGraph -Scopes "User.Read.All"
```

That is delegated login. It can expire and require manual sign-in again.

Use app-only login instead:

```powershell
Connect-MgGraph -TenantId "<TENANT_ID>" -ClientId "<CLIENT_ID>" -CertificateThumbprint "<CERTIFICATE_THUMBPRINT>"
```

This is better for scheduled jobs.

## Files

| File | Purpose |
|---|---|
| `scripts/Check-M365PasswordNeverExpires.ps1` | Daily check script |
| `scripts/Register-DailyScheduledTask.ps1` | Creates a Windows Scheduled Task |
| `scripts/Create-LocalMachineCertificate.ps1` | Creates a certificate for app-only auth |
| `.github/workflows/daily-passwordneverexpires-check.yml` | GitHub Actions daily check |
| `docs/Conversation-Summary.md` | Sanitised conversation summary |

## GitHub Actions Daily Check

This repo can also run the check in GitHub Actions every day.

The workflow file is:

```text
.github/workflows/daily-passwordneverexpires-check.yml
```

It runs daily at:

```text
00:00 UTC
```

That is:

```text
08:00 Malaysia time
```

You can also run it manually from the GitHub **Actions** tab.

### Required GitHub Secrets

Go to:

```text
GitHub repo > Settings > Secrets and variables > Actions > New repository secret
```

Create these secrets:

| Secret name | Value |
|---|---|
| `M365_TENANT_ID` | Microsoft Entra Directory tenant ID |
| `M365_CLIENT_ID` | App registration Application client ID |
| `M365_CLIENT_SECRET` | App registration client secret |
| `M365_TARGET_USER` | Target email, for example `abc@abc.com.my` |

Do not put the real email inside public files.

Use `M365_TARGET_USER` secret instead.

### Required Microsoft Graph Permission

The Entra app registration needs:

```text
Microsoft Graph > Application permission > User.Read.All
```

Then click:

```text
Grant admin consent
```

### Good GitHub Actions Result

```text
RequireChangePasswordNextLogin : NO
PasswordNeverExpires           : YES
Status                         : PASS
```

If the result is `FAIL`, the workflow fails.

That means the account is not in the expected password state.

## Step 1: Prepare Folder On Local Server

Create this folder:

```text
C:\M365PasswordCheck
```

Copy the `scripts` folder into it.

Final structure:

```text
C:\M365PasswordCheck\scripts\Check-M365PasswordNeverExpires.ps1
C:\M365PasswordCheck\scripts\Register-DailyScheduledTask.ps1
C:\M365PasswordCheck\scripts\Create-LocalMachineCertificate.ps1
```

## Step 2: Install Microsoft Graph PowerShell

Run PowerShell as Administrator:

```powershell
Set-ExecutionPolicy RemoteSigned -Scope LocalMachine
Install-Module Microsoft.Graph -Scope AllUsers -Force
```

If prompted for NuGet or repository trust, choose `Y` or `A`.

## Step 3: Create Certificate

Run:

```powershell
cd C:\M365PasswordCheck\scripts
.\Create-LocalMachineCertificate.ps1
```

It will create:

```text
C:\M365PasswordCheck\cert\M365PasswordCheck.cer
```

Save the displayed thumbprint.

## Step 4: Create Entra App Registration

In Microsoft Entra admin centre:

1. Go to **Identity**.
2. Go to **Applications**.
3. Go to **App registrations**.
4. Click **New registration**.
5. Name it:

```text
M365 PasswordNeverExpires Daily Check
```

6. Choose **Accounts in this organisational directory only**.
7. Register it.
8. Copy:

```text
Application client ID
Directory tenant ID
```

## Step 5: Upload Certificate

Inside the app registration:

1. Go to **Certificates & secrets**.
2. Go to **Certificates**.
3. Upload:

```text
C:\M365PasswordCheck\cert\M365PasswordCheck.cer
```

## Step 6: Add Graph API Permission

Inside the app registration:

1. Go to **API permissions**.
2. Click **Add a permission**.
3. Choose **Microsoft Graph**.
4. Choose **Application permissions**.
5. Add:

```text
User.Read.All
```

6. Click **Grant admin consent**.

## Step 7: Edit The Check Script

Open:

```text
C:\M365PasswordCheck\scripts\Check-M365PasswordNeverExpires.ps1
```

Update these values:

```powershell
$TenantId = "<TENANT_ID>"
$ClientId = "<CLIENT_ID>"
$CertificateThumbprint = "<CERTIFICATE_THUMBPRINT>"
$UserPrincipalName = "abc@abc.com.my"
```

For your real server, replace `abc@abc.com.my` locally only.

Do not commit the real email to a public repo.

## Step 8: Test Manually

Run:

```powershell
cd C:\M365PasswordCheck\scripts
.\Check-M365PasswordNeverExpires.ps1
```

Good result:

```text
RequireChangePasswordNextLogin : NO
PasswordNeverExpires           : YES
Status                         : PASS
```

## Step 9: Schedule Daily Run

Run PowerShell as Administrator:

```powershell
cd C:\M365PasswordCheck\scripts
.\Register-DailyScheduledTask.ps1
```

It will create a daily task.

Default time:

```text
08:00
```

## Step 10: Check Logs

Logs are saved here:

```text
C:\M365PasswordCheck\logs
```

Latest result will be saved as:

```text
C:\M365PasswordCheck\logs\latest-password-status.json
```

## Status Meaning

| Field | Good value | Meaning |
|---|---:|---|
| `RequireChangePasswordNextLogin` | `NO` | User is not forced to change password next login |
| `PasswordNeverExpires` | `YES` | User password does not expire |
| `Status` | `PASS` | Daily check passed |

If status is `FAIL`, check the JSON log and Microsoft 365 settings.
