$ErrorActionPreference = "Stop"

$CertFolder = "C:\M365PasswordCheck\cert"
$CertName = "M365PasswordCheck"
$CertPath = Join-Path $CertFolder "$CertName.cer"

if (-not (Test-Path $CertFolder)) {
    New-Item -Path $CertFolder -ItemType Directory -Force | Out-Null
}

$cert = New-SelfSignedCertificate `
    -Subject "CN=$CertName" `
    -CertStoreLocation "Cert:\LocalMachine\My" `
    -KeyExportPolicy Exportable `
    -KeySpec Signature `
    -KeyLength 2048 `
    -KeyAlgorithm RSA `
    -HashAlgorithm SHA256 `
    -NotAfter (Get-Date).AddYears(2)

Export-Certificate `
    -Cert $cert `
    -FilePath $CertPath `
    -Force | Out-Null

Write-Host ""
Write-Host "Certificate created." -ForegroundColor Green
Write-Host "Certificate file to upload to Entra app:"
Write-Host $CertPath -ForegroundColor Cyan
Write-Host ""
Write-Host "Certificate thumbprint:"
Write-Host $cert.Thumbprint -ForegroundColor Yellow
Write-Host ""
Write-Host "Save this thumbprint into Check-M365PasswordNeverExpires.ps1."
