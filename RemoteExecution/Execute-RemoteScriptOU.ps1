<#
.NAME
Execute-RemoteScriptPC

.SYNOPSIS
    An easy way to execute a script that already exists in IT share on an OU and all the Computers within, including sub OUs

.SYNTAX


.DESCRIPTION
    An easy way to execute a script that already exists in IT share on an  OU and all the Computers within, including sub OUs. Prompts user for an OU name and a Dialog box for the script location and name.
    Relies on a PSsessionconfiguration that must already exist on the remote PC: COD-IT

.PARAMETERS


.INPUTS
    None

.OUTPUTS
    None

.NOTES


.RELATED LINKS

#>

[cmdletbinding()]
param()



[string] $SB = "OU=Raleigh,OU=Circle Graphics,DC=CircleGraphicsOnline,DC=com"
[string] $Directory = "\\NC-Fileshare\Departments\IT\Powershell\"
[string] $File = ""


<#
-have user enter an OU name
-Get the AD OU object
-Use the AD OU object as the searchbase for Computers later when using invoke command
#>

$Selection = Read-Host "Please enter the OU you want to run script against" 
$OU = Get-ADOrganizationalUnit -SearchBase $SB -Filter { Name -like $Selection }
$SB = $OU | select -ExpandProperty DistinguishedName





<#
-Promtp user with a GUI dialog box for script selection
-store the file in $file

#>

[System.Reflection.Assembly]::LoadWithPartialName("System.windows.forms") | Out-Null
    
$OpenFileDialog = New-Object System.Windows.Forms.OpenFileDialog
$OpenFileDialog.initialDirectory = $Directory
$OpenFileDialog.filter = "PS1 (*.PS1)| *.PS1"
$OpenFileDialog.ShowDialog() | Out-Null
$File = $OpenFileDialog.filename



<#
Warn user and give change to exit
#>

Write-Warning "The Script $File will now be run on $OU"

$Confirm = Read-Host "Please Press 'C' to Continue..."
If($Confirm -ine "C")
{
    exit
}




<#
-check OU name did not return more than one result or returned no results
-use the $SB variable to get the computers neccessary
-iterate through each pc and execute the script that user selected.
#>


If($OU.Name.Count -eq 1)
{
    $Computers = Get-ADComputer -SearchBase "$SB" -Filter { Name -like "*" }

    ForEach($PC in $Computers)
    { 
        Invoke-Command -ComputerName $PC.Name -FilePath $File -ConfigurationName COD-IT -AsJob

    }
    
}
Else
{
    Write-Warning "OU entered was not equal to 1"
}

