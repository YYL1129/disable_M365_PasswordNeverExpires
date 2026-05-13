param(
    [string]$TenantId = "<TENANT_ID>",
    [string]$ClientId = "<CLIENT_ID>",
    [string]$CertificateThumbprint = "<CERTIFICATE_THUMBPRINT>",
    [string]$UserPrincipalName = "abc@abc.com.my",
    [string]$LogFolder = "C:\M365PasswordCheck\logs"
)

$ErrorActionPreference = "Stop"

if ($TenantId -like "<*>" -or $ClientId -like "<*>" -or $CertificateThumbprint -like "<*>") {
    throw "Update TenantId, ClientId, and CertificateThumbprint before running this script."
}

if (-not (Test-Path $LogFolder)) {
    New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null
}

Import-Module Microsoft.Graph.Users
Import-Module Microsoft.Graph.Authentication

Connect-MgGraph `
    -TenantId $TenantId `
    -ClientId $ClientId `
    -CertificateThumbprint $CertificateThumbprint `
    -NoWelcome

$user = Get-MgUser `
    -UserId $UserPrincipalName `
    -Property DisplayName,UserPrincipalName,PasswordProfile,PasswordPolicies

$requireChangePasswordNextLogin = if ($user.PasswordProfile.ForceChangePasswordNextSignIn -eq $true) { "YES" } else { "NO" }
$passwordNeverExpires = if ($user.PasswordPolicies -like "*DisablePasswordExpiration*") { "YES" } else { "NO" }

$status = if ($requireChangePasswordNextLogin -eq "NO" -and $passwordNeverExpires -eq "YES") { "PASS" } else { "FAIL" }

$result = [PSCustomObject]@{
    CheckedAt = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    DisplayName = $user.DisplayName
    Email = $user.UserPrincipalName
    RequireChangePasswordNextLogin = $requireChangePasswordNextLogin
    PasswordNeverExpires = $passwordNeverExpires
    Status = $status
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$jsonPath = Join-Path $LogFolder "password-status-$timestamp.json"
$latestPath = Join-Path $LogFolder "latest-password-status.json"

$result | ConvertTo-Json | Set-Content -Path $jsonPath -Encoding UTF8
$result | ConvertTo-Json | Set-Content -Path $latestPath -Encoding UTF8

$result | Format-List

if ($status -ne "PASS") {
    throw "Password status check failed. Check $latestPath"
}
