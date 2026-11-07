[CmdletBinding()] # Enables -Debug parameter for troubleshooting
param ()

# Set vars to the script and the parent path
$ScriptPath = Split-Path -Parent $MyInvocation.MyCommand.Definition
$ParentPath = Split-Path -Parent $ScriptPath

# Import the UpdateChocolateyPackage function
. (Join-Path $ParentPath 'Chocolatey-Package-Updater.ps1')

# Create a hash table to store package information
# The download link always serves the latest build; the version comes from the EXE's ProductVersion
$packageInfo = @{
    PackageName = "revo-uninstaller"
    FileUrl     = 'https://download.revouninstaller.com/download/revosetup.exe'
    AutoPush    = $true
    EnvFilePath = "..\.env"
}

# Call the UpdateChocolateyPackage function and pass the hash table
UpdateChocolateyPackage @packageInfo
