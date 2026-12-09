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


$Computers = ( Get-CGWorkstations -Morrisville).Name

$Cred = (Get-Credential Circle\COD-PowerShell)

$Script = 
{

    if (( Get-PSSessionConfiguration ) -notcontains "COD-IT" )
    {
        Register-PSSessionConfiguration -Name COD-IT -RunAsCredential $Using:Cred -Force
        #Register-PSSessionConfiguration -Name COD-IT -RunAsCredential Circle\COD-PowerShell -Force
    }

}


ForEach($PC in $Computers)
{
    if( Test-WSMan $PC )
    { 
        Invoke-Command -ComputerName $PC -ScriptBlock $Script
    }                                                                                     
}