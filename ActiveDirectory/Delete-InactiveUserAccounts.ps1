<#
.SYNOPSIS
TODO: Add summary

.DESCRIPTION
TODO: Add detailed description

.NOTES
Author: mmorin
Created: 2026-06-01
#>


$SB = "OU=Org,OU=Finance,OU=Contoso,DC=contoso,DC=com"
$LogPath = "\\NC-Fileshare\Departments\IT\PowerShell\Logs\Delete-InactiveUserAccounts.Log"

$DisabledUsers = Search-ADAccount -SearchBase $SB -AccountDisabled -UsersOnly
$UsersToDelete = $DisabledUsers | Where-Object { $_.LastLogonDate -lt ((Get-Date).AddMonths(-3))}

Write-Warning "There are $($UsersToDelete.Count) Users that are more than 3 months stale..."
    if ((Read-Host -Prompt "Press X to view user list...") -ine "X" ){ Exit }

$UsersToDelete.ForEach({"$($_.Name)" + "   " + "$($_.LastLogOnDate)"})

if ((Read-Host -Prompt "Press D to continue with the deletion process...") -ine "D" ){ Exit }


Foreach($User in $UsersToDelete)
{   
    $Groups = $User | Get-ADPrincipalGroupMembership
    $LogGroups = ""
    Foreach($Group in $Groups)
    {
        $LogGroups += $Group.Name + ", "
    }

    try
    {
        Remove-ADUser $User
        $logentry = "$(Get-Date) Deleted User: $($User.Name) AccountEnabled = $($User.Enabled) LastLogonDate = $($User.LastLogonDate) `r`nGroup MemberShip: $($LogGroups)" #.ForEach({$_.Name}))"
    }
    catch 
    {
        $logentry = "$(Get-Date) Failed to Delete User $($User.Name)"
    }

    
    $logentry | Out-File -FilePath $LogPath -Append
}
