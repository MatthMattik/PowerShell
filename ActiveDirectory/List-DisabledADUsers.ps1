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

Search-ADAccount -AccountDisabled -SearchBase $SB -UsersOnly | select Name

