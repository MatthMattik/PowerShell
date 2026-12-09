<#
.SYNOPSIS
    Lists programs that need a shared .NET runtime, and which version each needs.

.DESCRIPTION
    Searches folders for *.runtimeconfig.json files. A .NET program that uses a
    shared .NET runtime has one of these files next to it, naming the runtime and
    the version it needs. Use the results to see whether an installed .NET
    runtime is still needed before you uninstall it.

    Programs that carry their own copy of .NET ("self-contained") don't need an
    installed runtime, so they're left out unless you use -IncludeSelfContained.

    Files inside Program Files\dotnet are skipped, because they belong to .NET
    itself. Folders you don't have permission to read are skipped without a
    message.

.PARAMETER Path
    One or more folders to search, including all of their subfolders. The
    default is Program Files, Program Files (x86), AppData\Local,
    AppData\Roaming, and %USERPROFILE%\.dotnet (where .NET global tools are
    installed).

    ProgramData isn't searched by default: it rarely holds programs, and it can
    take several minutes to search. To include it, add $env:ProgramData here.

.PARAMETER IncludeSelfContained
    Also lists self-contained programs, with the Framework "(self-contained)"
    and the version of .NET they carry.

.EXAMPLE
    .\Find-DotNetApps.ps1

    Searches the default folders and lists every program that needs a shared
    runtime. This can take a minute, mostly because of AppData.

.EXAMPLE
    .\Find-DotNetApps.ps1 -IncludeSelfContained

    Also lists programs that carry their own copy of .NET.

.EXAMPLE
    .\Find-DotNetApps.ps1 -Path 'D:\Apps', $env:ProgramData -Verbose

    Searches D:\Apps and ProgramData instead of the default folders, and shows
    each folder as its search starts.

.EXAMPLE
    .\Find-DotNetApps.ps1 | Where-Object Version -like '6.*'

    Lists programs that ask for a shared .NET 6 runtime. Check the RollForward
    column: a program with Major or LatestMajor also runs on a newer version,
    so it doesn't strictly need .NET 6.

.EXAMPLE
    .\Find-DotNetApps.ps1 | Group-Object Framework, { ($_.Version -split '\.')[0] } | Sort-Object Name | Select-Object Count, Name

    Summarizes the results: how many programs need each runtime and major
    version.

.OUTPUTS
    One object per runtime a program needs, with these properties:

    Framework    The shared runtime: Microsoft.NETCore.App (the base runtime),
                 Microsoft.WindowsDesktop.App (WPF and Windows Forms),
                 Microsoft.AspNetCore.App (web), or (self-contained) when
                 -IncludeSelfContained is used.
    Version      The version the program asks for. For a self-contained
                 program, the version of .NET it carries.
    RollForward  Whether a newer runtime is accepted. Empty, Minor or
                 LatestMinor: any newer version with the same major number
                 (8.x for a program that asks for 8.0). Major or LatestMajor:
                 newer major versions too. LatestPatch: the same major and
                 minor number only (8.0.x). Disable: the exact version only.
    App          Full path of the program, without its .exe or .dll extension.

.NOTES
    Only reads files; it doesn't change anything.

    Not found by this script:
    - .NET Framework 4.x programs. They use the .NET Framework built into
      Windows and don't have a runtimeconfig.json file.
    - Programs packed into a single .exe file, which keep this file inside
      the .exe.

    Works in Windows PowerShell 5.1 and PowerShell 7.

.LINK
    https://learn.microsoft.com/en-us/dotnet/core/versions/selection
#>

[CmdletBinding()]
param(
    [string[]]$Path = @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA, $env:APPDATA, "$env:USERPROFILE\.dotnet"),

    [switch]$IncludeSelfContained
)

# The .NET install folder holds the SDK's own tools; those are reported separately by dotnet --list-sdks.
$dotnetDir = Join-Path $env:ProgramFiles 'dotnet'

foreach ($root in $Path) {
    if (-not (Test-Path -LiteralPath $root)) { continue }
    Write-Verbose "Scanning $root"
    Get-ChildItem -LiteralPath $root -Filter '*.runtimeconfig.json' -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object { -not $_.FullName.StartsWith($dotnetDir, [StringComparison]::OrdinalIgnoreCase) } |
        ForEach-Object {
            $file = $_
            try {
                # .NET allows // comment lines in these files, but Windows PowerShell 5.1's ConvertFrom-Json doesn't.
                $json = (Get-Content -LiteralPath $file.FullName -Raw) -replace '(?m)^\s*//.*$', ''
                $options = ($json | ConvertFrom-Json -ErrorAction Stop).runtimeOptions
            }
            catch {
                Write-Warning "Skipped $($file.FullName): it isn't valid JSON."
                return
            }
            $app = $file.FullName -replace '\.runtimeconfig\.json$', ''
            $needed = @($options.framework) + @($options.frameworks) | Where-Object { $_ }
            foreach ($framework in $needed) {
                [pscustomobject]@{
                    Framework   = $framework.name
                    Version     = $framework.version
                    RollForward = $options.rollForward
                    App         = $app
                }
            }
            if ($IncludeSelfContained -and -not $needed -and $options.includedFrameworks) {
                [pscustomobject]@{
                    Framework   = '(self-contained)'
                    Version     = @($options.includedFrameworks)[0].version
                    RollForward = $null
                    App         = $app
                }
            }
        }
}
