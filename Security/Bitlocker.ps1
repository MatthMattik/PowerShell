<#
.SYNOPSIS
Checks Active Directory to determine if a computer has BitLocker recovery keys escrowed (msFVE-RecoveryInformation objects).

.PARAMETER ComputerName
One or more computer names (SAM account name without trailing $ is fine).

.PARAMETER SearchBase
Optional DN of an OU/container to limit the search (improves speed in large domains).

.PARAMETER ShowPasswords
If set, includes the actual recovery password values (msFVE-RecoveryPassword) in output.

.EXAMPLE
.\Check-BitLockerKeyInAD.ps1 -ComputerName PC-123

.EXAMPLE
"PC-1","PC-2" | .\Check-BitLockerKeyInAD.ps1 -ShowPasswords

.EXAMPLE
.\Check-BitLockerKeyInAD.ps1 -ComputerName PC-123 -SearchBase "OU=Workstations,DC=contoso,DC=com"
#>

[CmdletBinding()]
param(
    [Parameter(ValueFromPipeline=$true, ValueFromPipelineByPropertyName=$true)]
    [Alias("Name","CN","Computer")]
    [string[]]$ComputerName,

    [Parameter(Mandatory=$false)]
    [string]$SearchBase,

    [switch]$ShowPasswords
)

# Add-BitLockerKeyProtector -MountPoint C: -RecoveryPasswordProtector
# Enable-BitLocker -MountPoint C: -UsedSpaceOnly -TpmProtector


$ComputerName = "RLWD-tsc-inv01"

$hasKey = Get-ADObject -Filter 'objectClass -eq "msFVE-RecoveryInformation"' `
    -SearchBase (Get-ADComputer $ComputerName).DistinguishedName `
    -SearchScope OneLevel

if ($hasKey) {
    Write-Host "BitLocker key is present in AD." -ForegroundColor Green
} else {
    Write-Host "No BitLocker key found in AD." -ForegroundColor Red
    Invoke-Command -ComputerName $ComputerName -ScriptBlock { Enable-BitLocker -MountPoint "C:" -UsedSpaceOnly -RecoveryPasswordProtector -SkipHardwareTest }
}
