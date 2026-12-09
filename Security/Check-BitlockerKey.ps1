<#
.NAME
    Provides the name of the cmdlet, function, or script.

.SYNOPSIS
    Offers a brief, one-line description of what the command does.

.DESCRIPTION
    Presents a more detailed explanation of the command's functionality.

.RELATED LINKS
    Lists relevant help topics or online resources for further information.
    https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_comment_based_help?view=powershell-5.1

.REMARKS
    Contains additional notes or considerations about the command.
#>




# Replace with the computer's name (NetBIOS or pre‑Windows 2000 name)
$ComputerName = "RMWD-alongley"

# Find the computer object
$comp = Get-ADComputer -Identity $ComputerName

# Enumerate child msFVE-RecoveryInformation objects and select the newest
$key = Get-ADObject -SearchBase $comp.DistinguishedName -LDAPFilter "(objectClass=msFVE-RecoveryInformation)" -Properties msFVE-RecoveryPassword, whenCreated | Sort-Object whenCreated -Descending

$key.msFVE-RecoveryPassword
