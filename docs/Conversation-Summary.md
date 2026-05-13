# Sanitised Conversation Summary

This document summarises the Microsoft 365 PasswordNeverExpires setup.

All private values are removed.

## Original Goal

Check whether one Microsoft 365 email account is forced to change password.

Then set the account so the password does not expire.

Then create a daily scheduled check on a local server.

## Privacy Handling

The real email address from the live admin session must not be placed in a public repository.

Public examples use:

```text
abc@abc.com.my
```

Do not publish:

- real email addresses
- tenant IDs
- client IDs
- certificate thumbprints
- admin usernames
- server names
- screenshots
- JSON logs

## Commands Used For Manual Check

```powershell
$user = "abc@abc.com.my"

$u = Get-MgUser -UserId $user -Property DisplayName,UserPrincipalName,PasswordProfile,PasswordPolicies

[PSCustomObject]@{
    DisplayName = $u.DisplayName
    Email = $u.UserPrincipalName
    RequireChangePasswordNextLogin = if ($u.PasswordProfile.ForceChangePasswordNextSignIn -eq $true) { "YES" } else { "NO" }
    PasswordNeverExpires = if ($u.PasswordPolicies -like "*DisablePasswordExpiration*") { "YES" } else { "NO" }
}
```

## Command Used To Disable Password Expiry

```powershell
$user = "abc@abc.com.my"

Update-MgUser -UserId $user -PasswordPolicies "DisablePasswordExpiration"
```

## Good Result

```text
RequireChangePasswordNextLogin : NO
PasswordNeverExpires           : YES
```

Meaning:

- The user is not forced to change password at next login.
- The user's password does not expire.

## Daily Server Check

For a local server running 24 hours, use app-only Microsoft Graph authentication.

Do not rely on browser login.

Use:

```powershell
Connect-MgGraph -TenantId "<TENANT_ID>" -ClientId "<CLIENT_ID>" -CertificateThumbprint "<CERTIFICATE_THUMBPRINT>"
```

The scheduled task runs:

```text
C:\M365PasswordCheck\scripts\Check-M365PasswordNeverExpires.ps1
```

Logs are saved to:

```text
C:\M365PasswordCheck\logs
```
