<#
.SYNOPSIS
TODO: Add summary

.DESCRIPTION
TODO: Add detailed description

.NOTES
Author: mmorin
Created: 2026-06-01
#>


[string] $SB = "OU=Workstations,OU=Raleigh,OU=Circle Graphics,DC=CircleGraphicsOnline,DC=com"
$Selection = Read-Host "Please enter the OU you want to run script against" 
$OU = Get-ADOrganizationalUnit -SearchBase $SB -Filter { Name -like $Selection }
$SB = $OU | select -ExpandProperty DistinguishedName

If($OU.Name.Count -eq 1)
{
    $Computers = Get-ADComputer -SearchBase "$SB" -Filter { Name -like "*" }

    ForEach($PC in $Computers)
    { 
        Test-WSMan -ComputerName $PC.Name

    }
    
}
Else
{
    Write-Warning "OU entered was not equal to 1"
}
