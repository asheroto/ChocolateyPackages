$ErrorActionPreference = "Stop"

$version = "27.3.0"

$packageArgs = @{
    packageName    = "TablePlus"
    fileType       = "exe"
    url            = "https://files.tableplus.com/windows/${version}/TablePlusSetup.exe"
    checksum       = "4CFA924B3331CF6AC1140F8859A1162ADC8DA7907B24DCB6D4DB33B2420F9384"
    checksumType   = "sha256"
    silentArgs     = "/VERYSILENT"
    validExitCodes = @(0)
    softwareName   = "TablePlus"
}


Install-ChocolateyPackage @packageArgs
