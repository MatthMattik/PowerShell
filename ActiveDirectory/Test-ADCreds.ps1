<#
.SYNOPSIS
    Tests if the provided credentials are valid for Active Directory

.DESCRIPTION
    Tests if the provided credentials are valid for Active Directory. Typically used for server accouunt testing and password management.

.NOTES


.LINK

#>


$creds = Get-Credential
Function Test-ADCreds {
    param($username, $password)
    $null -ne (New-Object DirectoryServices.DirectoryEntry "", $username, $password).psbase.name
}


Test-ADCreds -username $creds.UserName -password $creds.GetNetworkCredential().Password
