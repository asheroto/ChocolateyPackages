$ErrorActionPreference = "Stop"

$version = "27.5.0"

$packageArgs = @{
    packageName    = "TablePlus"
    fileType       = "exe"
    url            = "https://files.tableplus.com/windows/${version}/TablePlusSetup.exe"
    checksum       = "8EF07511EF09A3F41E56F863CD629F8807D63C587BB5EBE2B0BEEB7D0A8E7246"
    checksumType   = "sha256"
    silentArgs     = "/VERYSILENT"
    validExitCodes = @(0)
    softwareName   = "TablePlus"
}


Install-ChocolateyPackage @packageArgs
