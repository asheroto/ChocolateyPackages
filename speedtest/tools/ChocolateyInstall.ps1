$ErrorActionPreference = 'Stop'

$toolsDir = [System.IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Definition)
$PackageParameters = Get-PackageParameters

# Parameters
$installDir = if ($PackageParameters.InstallDir) { $PackageParameters.InstallDir } else { $toolsDir }

$packageArgs = @{
    packageName   = $env:ChocolateyPackageName
    unzipLocation = $installDir
    version       = "1.3.0"
    url           = "https://install.speedtest.net/app/cli/ookla-speedtest-${VERSION}-win64.zip"
    checksum      = "6607AF8F02D293E735B96D0EB25275F990BD28E8A847A3719D72DECC9BF8F10F"
    checksumType  = "sha256"
}
Install-ChocolateyZipPackage @packageArgs

$targetPath = [System.IO.Path]::Combine($installDir, 'speedtest.exe')

# Add StartMenu shortcut
if ($PackageParameters.StartMenuShortcut) {
    Write-Output "Adding Start Menu shortcut..."
    $programsPath = [System.IO.Path]::Combine($env:ProgramData, 'Microsoft', 'Windows', 'Start Menu', 'Programs')
    $programsFilePath = [System.IO.Path]::Combine($programsPath, 'Speedtest CLI.lnk')
    Install-ChocolateyShortcut -ShortcutFilePath $programsFilePath -TargetPath $targetPath
}