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




#$Credential = get-credential -Message "Sensaria Admin Credentials" -UserName "Sensaria\"  

$Domain1DC = "10.10.10.10"
$Domain2DC = "10.10.10.10"

$SB = "OU=Org,OU=Finance,OU=Contoso,DC=contoso,DC=com"

$DistroName = "y*"

$SenDistroList = Get-Adgroup -Filter { Name -like $DistroName } -Property Members -SearchBase $SB -Server $SensariaDC

#$CircleDistroList = Get-Adgroup -Filter { Name -like $DistroName } -Server $CircleDC
$Credential = Get-Credential -UserName "" -Message "enter"

foreach($SenDistro in $SenDistroList)
{  
    $SenMember = @()
    $CGDistroMembers = @()
    
    if($SenDistro.Members.Count -gt 0)
    {
        Write-Output "$($SenDistro.Name) - already has members, Skipping" | Out-File -FilePath S:\DistroLog.txt -Append
        continue
    }
    

    try {
        $CircleDistro = Get-Adgroup $SenDistro -ErrorAction Stop
    }
    catch {
        Write-Output "$($SenDistro.Name) not found in Circle Domain, Skipping " | Out-File -FilePath S:\DistroLog.txt -Append
        continue
    }

    

    if($CircleDistro.GroupCategory -eq "Security")
    {
        Write-Output "$($CircleDistro.Name) - is a security group in circle, Skipping" | Out-File -FilePath S:\DistroLog.txt -Append
        continue
    }
    
    try {
        $CGDistroMembers = Get-ADGroupMember -Identity $CircleDistro.Name -Server $CircleDC -ErrorAction Stop
    }
    catch {
        Write-Output "$($SenDistro.Name) not found in Circle Domain, Skipping " | Out-File -FilePath S:\DistroLog.txt -Append
        continue
    }
        
    

    

    foreach($Member in $CGDistroMembers)
    {    
        
        if($Member.objectClass -like "user")
        {
            $SenMember = Get-ADUser -Filter { Name -like $Member.Name -and Enabled -eq "True" } -Server $SensariaDC
        }
        elseif($Member.objectClass -like "group") 
        {
            $SenMember = Get-ADGroup -Filter { Name -like $Member.Name} -Server $SensariaDC
        }
        else {
            #Write-Output "$($Member.Name) not found in sensaria.com domain when adding to $($Sendistro.Name)" | Out-File -FilePath S:\DistroLog.txt -Append
        }
    


        try {
            Add-ADGroupMember -Identity $SenDistro -Members $SenMember -Server $SensariaDC -Credential $Credential
            Write-Output "$($SenDistro.Name) Successfully Updated. $($SenMember.Name) added." | Out-File -FilePath S:\DistroLog.txt -Append
        }   
        catch {
            Write-Output "$($Sendistro.Name) - $($Member.Name) not found in domain01"  | Out-File -FilePath S:\DistroLog.txt -Append
        }
    }

}

