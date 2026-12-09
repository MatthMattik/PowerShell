<#
.SYNOPSIS
Checks Active Directory to determine if a computer has BitLocker recovery keys escrowed (msFVE-RecoveryInformation objects).

.PARAMETER ComputerName
One or more computer names (SAM account name without trailing $ is fine).

.PARAMETER SearchBase
Optional DN of an OU/container to limit the search (improves speed in large domains).

.PARAMETER ShowPasswords
If set, includes the actual recovery password values (msFVE-RecoveryPassword) in output.

.EXAMPLE
.\Check-BitLockerKeyInAD.ps1 -ComputerName PC-123

.EXAMPLE
"PC-1","PC-2" | .\Check-BitLockerKeyInAD.ps1 -ShowPasswords

.EXAMPLE
.\Check-BitLockerKeyInAD.ps1 -ComputerName PC-123 -SearchBase "OU=Workstations,DC=contoso,DC=com"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$true, ValueFromPipeline=$true, ValueFromPipelineByPropertyName=$true)]
    [Alias("Name","CN","Computer")]
    [string[]]$ComputerName,

    [Parameter(Mandatory=$false)]
    [string]$SearchBase,

    [switch]$ShowPasswords
)

begin {
    Import-Module ActiveDirectory -ErrorAction Stop
}

process {
    foreach ($c in $ComputerName) {

        # Normalize: AD computer objects are typically stored as SAMAccountName ending with $
        # We'll search by Name (CN) first; if you prefer SAMAccountName, you can adjust.
        try {
            $adParams = @{
                Identity    = $c
                ErrorAction = 'Stop'
                Properties  = @('DistinguishedName')
            }

            # If Identity lookup fails due to ambiguity, fallback to filter search:
            $computer = $null
            try {
                $computer = Get-ADComputer @adParams
            } catch {
                $filter = "Name -eq '$c' -or SamAccountName -eq '$($c.TrimEnd('$'))$'"
                if ($SearchBase) {
                    $computer = Get-ADComputer -Filter $filter -SearchBase $SearchBase -Properties DistinguishedName -ErrorAction Stop
                } else {
                    $computer = Get-ADComputer -Filter $filter -Properties DistinguishedName -ErrorAction Stop
                }

                # If multiple results come back, pick the first and note ambiguity
                if ($computer -is [Array]) { $computer = $computer | Select-Object -First 1 }
            }

            if (-not $computer) {
                [pscustomobject]@{
                    ComputerName        = $c
                    FoundInAD           = $false
                    HasBitLockerKeyInAD = $false
                    KeyCount            = 0
                    LatestKeyDate       = $null
                    RecoveryPasswords   = $null
                    Notes               = "Computer object not found in AD."
                }
                continue
            }

            # BitLocker recovery information is stored as child objects under the computer object:
            # CN={GUID},CN=PCNAME,OU=...,DC=...
            $recoveryParams = @{
                Filter      = 'objectClass -eq "msFVE-RecoveryInformation"'
                SearchBase  = $computer.DistinguishedName
                SearchScope = 'OneLevel'
                Properties  = @('msFVE-RecoveryPassword','whenCreated','Name')
                ErrorAction = 'Stop'
            }

            $recoveryObjects = Get-ADObject @recoveryParams | Sort-Object whenCreated -Descending

            $hasKey   = ($recoveryObjects.Count -gt 0)
            $latest   = if ($hasKey) { $recoveryObjects[0].whenCreated } else { $null }

            $passwords = $null
            if ($ShowPasswords -and $hasKey) {
                $passwords = $recoveryObjects |
                    Select-Object -ExpandProperty 'msFVE-RecoveryPassword'
            }

            [pscustomobject]@{
                ComputerName        = $computer.Name
                FoundInAD           = $true
                HasBitLockerKeyInAD = $hasKey
                KeyCount            = ($recoveryObjects | Measure-Object).Count
                LatestKeyDate       = $latest
                RecoveryPasswords   = $passwords
                Notes               = if ($hasKey) { "Recovery information present." } else { "No msFVE-RecoveryInformation objects found." }
            }

        } catch {
            [pscustomobject]@{
                ComputerName        = $c
                FoundInAD           = $null
                HasBitLockerKeyInAD = $null
                KeyCount            = $null
                LatestKeyDate       = $null
                RecoveryPasswords   = $null
                Notes               = "Error: $($_.Exception.Message)"
            }
        }
    }
}