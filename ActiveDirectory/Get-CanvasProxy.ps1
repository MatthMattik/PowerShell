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

Get-ADUser -SearchBase $SB -Filter { Name -like "*" }  -Properties Name,Type,Mail,TargetAddress,ProxyAddresses,DistinguishedName | Select-Object -Property Name,Mail,@{N="ProxyAddresses";E={$_.Proxyaddresses }},TargetAddress,DistinguishedName | where-object { $_.Proxyaddresses -Like "*canvas*" } | Export-Csv -Path c:\gggg.csv
Get-ADGroup -Filter "GroupCategory -eq 'Distribution'" -Properties Name,Type,Mail,TargetAddress,ProxyAddresses,DistinguishedName | Select-Object -Property Name,Mail,@{N="ProxyAddresses";E={$_.Proxyaddresses }},TargetAddress,DistinguishedName | where-object { $_.Proxyaddresses -Like "*canvas*" }
