<#
.SYNOPSIS
   

.DESCRIPTION
    

.NOTES
    

.LINK
    

#>

$Computers =  @()

$Computers = "RLWD-ITWB"

Invoke-Command -ComputerName $Computers -FilePath "\\Sensaria\Raleigh\Office\Private\IT\PowerShell\push-test.ps1" #-ScriptBlock { Restart-Computer -Force } #| Select-Object -Property PSComputerName, Feature, Status | Where-Object -FilterScript {$_.Status -like "Enabled"} | Format-List




$ScriptName = Split-Path $PSCommandPath -Leaf
"`n"
Write-Warning "$ScriptName is now complete."
