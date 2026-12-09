<#
.NAME
Execute-RemoteScriptPC

.SYNOPSIS
    An easy way to execute a script that already exists in IT share on an individual Remote AD Computer

.SYNTAX


.DESCRIPTION
    An easy way to execute a script that already exists in IT share on an individual Remote AD Computer. Prompts user for a PC name and a Dialog box for the script location and name.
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

$PC = $Null
[string] $Userinput = ""

[string] $Directory = "\\Sensaria\Raleigh\Office\Private\IT\PowerShell"
[string] $File = ""


$Userinput = Read-Host -Prompt "Enter Full Name of a single PC in AD to run script against"
$PC = Get-ADComputer -Identity $Userinput


#Prompt user with a Dialogbox for script selection: 

[System.Reflection.Assembly]::LoadWithPartialName("System.windows.forms") | Out-Null
$OpenFileDialog = New-Object System.Windows.Forms.OpenFileDialog
$OpenFileDialog.InitialDirectory = $Directory
$OpenFileDialog.filter = "PS1 (*.PS1)| *.PS1"
$OpenFileDialog.ShowDialog() | Out-Null

$File = $OpenFileDialog.filename




Write-Warning "The Script $File will now be run on $($PC.Name)"

$Confirm = Read-Host "Please Press 'C' to Continue..."
If($Confirm -ine "C")
{
    exit
}




 Invoke-Command -ComputerName $PC.Name -FilePath $File -ConfigurationName COD-IT

    
    


