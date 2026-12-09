<#
.SYNOPSIS
   A brief description of the function or script. This keyword can be used only once in each topic.

.DESCRIPTION
    A detailed description of the function or script. This keyword can be used only once in each topic.

.NOTES
    Additional information about the function or script.

.LINK
    https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_comment_based_help?view=powershell-5.1

#>



$paths = @(
  "HKLM:\Software\Microsoft\Windows Script Host\Settings",
  "HKCU:\Software\Microsoft\Windows Script Host\Settings"
)

$result = foreach ($p in $paths) {
  if (Test-Path $p) {
    [PSCustomObject]@{
      Hive  = $p
      Enabled = (Get-ItemProperty $p -Name Enabled -ErrorAction SilentlyContinue).Enabled
    }
  }
}

if ($result.Enabled -contains 0) {
  "Windows Script Host is DISABLED"
} else {
  "Windows Script Host is ENABLED"
}












$ScriptName = Split-Path $PSCommandPath -Leaf
"`n"
Write-Warning "$ScriptName is now complete."