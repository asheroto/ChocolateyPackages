$ErrorActionPreference = "Stop"

# PreventChromeInstall.ps1 adds a registry entry to block Google Chrome installation via Piriform products.
Write-Output "Adding registry keys to prevent Google Chrome and Toolbar offers with Piriform products."
$preventChromeInstallPath = [System.IO.Path]::Combine([System.IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Definition), "PreventChromeInstall.ps1")
& $preventChromeInstallPath

# Language code
if ($Env:ChocolateyPackageParameters -match '/UseSystemLocale') {
    Write-Output "Using system locale"
    $locale = "/L=" + (Get-Culture).LCID
}

# Package args
$packageArgs = @{
    PackageName    = "recuva"
    SoftwareName   = "Recuva"
    Version        = '1.55.133'
    Url            = 'https://download.ccleaner.com/rcsetup155.exe'
    Checksum       = '6440C5E69E01DA6EC4345A7264145D65221A139A46C13E26A21AD18B04663244'
    ChecksumType   = "sha256"
    SilentArgs     = "/S $locale"
    ValidExitCodes = @(0, "-1073741819") # Odd return code from Recuva, but it does install successfully
}

# Install Chocolatey package
Install-ChocolateyPackage @packageArgs
