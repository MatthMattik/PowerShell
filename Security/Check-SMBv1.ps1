<#
.SYNOPSIS
   Checks all servers for the SMBV1 protocol and lists those that have it enabled

.DESCRIPTION
    Checks all servers for the SMBV1 protocol and lists those that have it enabled

.NOTES
    use 'Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol' to disable then reboot.

.LINK
    https://learn.microsoft.com/en-us/windows-server/storage/file-server/troubleshoot/detect-enable-and-disable-smbv1-v2-v3?tabs=server

#>

$Computers =  @()

$SB = {
    
    try {
        $SMB = Get-WindowsOptionalFeature -Online -FeatureName SMB1Protocol
    }
    catch {
        Write-Warning "Could not Detect SMBv1 on $env:computername"
        
    }
   
    
    [PSCustomObject]@{
                        Feature = $SMB.FeatureName
                        Status = $SMB.State
                    }
    }


$Computers = Get-NCServers -Circle -Sensaria | Select-Object -ExpandProperty DNSHostName

Invoke-Command -ComputerName $Computers -ScriptBlock $SB | Select-Object -Property PSComputerName, Feature, Status | Where-Object -FilterScript {$_.Status -like "Enabled"} | Format-List


Write-Warning "To remedy these servers....
Launch VScode or powershell as admin on your desktop
Enter the following commands:
Enter-PSsession -Computername 'Servername'
Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol
You will then be prompted to reboot. Enter 'Y'
Please Check for any issues upon server start"



$ScriptName = Split-Path $PSCommandPath -Leaf
"`n"
Write-Warning "$ScriptName is now complete."
