# Install the bundled CozyLife executable for Windows into a user directory.
# Validate the staged executable before replacing an existing installation.
#Requires -Version 5.1
[CmdletBinding()]
param(
    [string]$InstallDir,
    [switch]$Help
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ($Help) {
    Write-Output @'
Usage: .\install.ps1 [-InstallDir DIRECTORY] [-Help]

Install the executable bundled beside this script as "cozylife.exe".
The default directory is $env:LOCALAPPDATA\CozyLife\bin.
No administrator access is needed. Account settings and PATH are not changed.
'@
    return
}

$temporaryFile = $null
try {
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
        throw 'This script supports Windows only. On Linux or macOS, use install.sh.'
    }
    if (-not $PSBoundParameters.ContainsKey('InstallDir')) {
        if ([string]::IsNullOrWhiteSpace($env:LOCALAPPDATA)) {
            throw 'LOCALAPPDATA is not set. Specify -InstallDir.'
        }
        $InstallDir = Join-Path $env:LOCALAPPDATA 'CozyLife\bin'
    }
    if ([string]::IsNullOrWhiteSpace($InstallDir)) {
        throw '-InstallDir requires a directory.'
    }

    # Query Windows because an emulated PowerShell process can report a different architecture.
    # AddressWidth also covers 32-bit Windows installed on a 64-bit processor.
    $processor = Get-CimInstance -ClassName Win32_Processor -Property Architecture, AddressWidth |
        Select-Object -First 1
    if ($processor.AddressWidth -eq 32) {
        $architecture = '386'
    }
    else {
        switch ($processor.Architecture) {
            9 { $architecture = 'amd64' }
            12 { $architecture = 'arm64' }
            default { throw "Unsupported processor architecture: $($processor.Architecture)" }
        }
    }

    $sourceFile = Join-Path $PSScriptRoot "windows-${architecture}_cli.exe"
    if (-not (Test-Path -LiteralPath $sourceFile -PathType Leaf)) {
        throw "Missing executable: $sourceFile. Download it beside install.ps1."
    }
    # Resolve relative paths using PowerShell's current directory, not the process directory.
    $InstallDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($InstallDir)
    [System.IO.Directory]::CreateDirectory($InstallDir) | Out-Null
    $destination = Join-Path $InstallDir 'cozylife.exe'
    if (Test-Path -LiteralPath $destination) {
        $target = Get-Item -LiteralPath $destination -Force
        if ($target.PSIsContainer -or ($target.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) {
            throw "Installation target is a directory or symbolic link: $destination"
        }
    }

    # Keep the old executable intact if validation fails or Windows has locked it.
    $temporaryFile = Join-Path $InstallDir ('.cozylife-' + [guid]::NewGuid().ToString('N') + '.exe')
    [System.IO.File]::Copy($sourceFile, $temporaryFile)
    & $temporaryFile version
    if ($LASTEXITCODE -ne 0) {
        throw "The bundled executable exited with code $LASTEXITCODE; the existing installation was not replaced."
    }
    if ([System.IO.File]::Exists($destination)) {
        # PowerShell converts $null to an empty string; Replace requires a real null for no backup.
        [System.IO.File]::Replace($temporaryFile, $destination, [System.Management.Automation.Language.NullString]::Value)
    }
    else {
        [System.IO.File]::Move($temporaryFile, $destination)
    }

    $quotedDirectory = $InstallDir.Replace("'", "''")
    $quotedExecutable = $destination.Replace("'", "''")
    Write-Output "`nInstalled: $destination"
    Write-Output 'Add the directory to PATH for this terminal:'
    Write-Output ('  $env:Path = ''' + $quotedDirectory + ';'' + $env:Path')
    Write-Output 'For future terminals, add this directory to your user Path in Windows Environment Variables.'
    Write-Output "`nInitialize your account using the installed executable:"
    Write-Output '  $env:CL_AUTH_CODE = ''your_auth_code'''
    Write-Output "  & '$quotedExecutable' init"
    Write-Output '  Remove-Item Env:CL_AUTH_CODE'
}
catch {
    Write-Error $_ -ErrorAction Continue
    exit 1
}
finally {
    if ($temporaryFile -and [System.IO.File]::Exists($temporaryFile)) {
        [System.IO.File]::Delete($temporaryFile)
    }
}
