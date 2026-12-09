<#
.NAME
    PowerShell-Script

.SYNOPSIS
    A template for a new powershell script

.SYNTAX


.DESCRIPTION
    A template for a new powershell script

.PARAMETERS


.INPUTS


.OUTPUTS


.NOTES


.RELATED LINKS

#>

$cred = Get-Credential
Invoke-Command -ComputerName LMWS-CloudSync.corp.sensaria.com -Credential $cred -ScriptBlock {Start-ADsyncSyncCycle -PolicyType Delta}