<#
.SYNOPSIS
TODO: Add summary

.DESCRIPTION
TODO: Add detailed description

.NOTES
Author: mmorin
Created: 2026-06-01
#>
$Userlist = Import-Csv -Path 'C:\Users\mmorin\downloads\Temp to core emails.csv'


#$FullUser = Read-Host -Prompt "Enter new AD user name"

foreach($User in $Userlist)
{

$Name = $user.First + " " + $User.Last
$SamAccountName = $User.First + "." + $User.last
$UserPrincipleName = $SamAccountName + "@contoso.com"
$User.Email = $UserPrincipleName


if($SamAccountName.Length -ge 20)
{
    $SamAccountName = $SamAccountName.Substring(0,19)
}

try
{
Get-ADUser $SamAccountName | Out-Null
Write-Warning "$SamAccountName exists already. skipping."
continue
}
catch{}



#generate random password
$Password = $null
for($i=0;$i -le 8;$i++)
{
    $Password += [char] ( (65..90) + (97..126) | Get-Random )


}
    
  
  #add a special character
  $Password += [char] ( (58..64) + (91..95) | Get-Random )
  #add a number
  $Password += 0..9 | Get-Random

  $User.Password = $Password
  $SecurePassword = ConvertTo-SecureString -String $Password -AsPlainText -Force

    New-ADUser -Name $Name -SamAccountName $SamAccountName -GivenName $User.First -Surname $User.last -DisplayName $Name -UserPrincipalName $UserPrincipleName -EmailAddress $UserPrincipleName -ChangePasswordAtLogon $False -PasswordNeverExpires $True -Enabled $True -AccountPassword $SecurePassword -ErrorAction Stop
    Write-Warning "$Name created"
    Add-ADGroupMember -Identity "CGArt" -Members $SamAccountName
    Add-ADGroupMember -Identity "cdpemployees" -Members $SamAccountName
    Add-ADGroupMember -Identity "CDP-NC" -Members $SamAccountName
    Add-ADGroupMember -Identity "O365_ExchangeMailboxes" -Members $SamAccountName
    Add-ADGroupMember -Identity "O365_ExchOnline_Plan1" -Members $SamAccountName
    Add-ADGroupMember -Identity "Restrict Email Access to On-Prem" -Members $SamAccountName

    Get-ADuser -Identity $SamAccountName | Move-ADObject -TargetPath "OU=Users,OU=Exchange Mailboxes,OU=Circle Graphics,DC=circlegraphicsonline,DC=com"

}

$Userlist | Export-Csv -LiteralPath "S:\NewCores.csv"



