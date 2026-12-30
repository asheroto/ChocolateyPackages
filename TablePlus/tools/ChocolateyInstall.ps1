$ErrorActionPreference = "Stop"

$version = "27.6.0"

$packageArgs = @{
    packageName    = "TablePlus"
    fileType       = "exe"
    url            = "https://files.tableplus.com/windows/${version}/TablePlusSetup.exe"
    checksum       = "D5E0B9A42F97CBB878E48EF222BB811F86BCBA956CA77AEEEBA32F506ADC1780"
    checksumType   = "sha256"
    silentArgs     = "/VERYSILENT"
    validExitCodes = @(0)
    softwareName   = "TablePlus"
}


Install-ChocolateyPackage @packageArgs
