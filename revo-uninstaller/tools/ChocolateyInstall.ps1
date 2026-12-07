$ErrorActionPreference = 'Stop'

$version = '2.7.5'

# Each release lives in its own CDN folder (ruf272 for 2.7.2), so older package versions keep downloading the build they were checksummed against.
# Named urlTemplate so the updater's url replacement does not overwrite it with the unversioned download link.
$urlTemplate = 'https://revouninstaller.b-cdn.net/ruf{0}/revosetup.exe'

$packageArgs = @{
    packageName    = 'revo-uninstaller'
    softwareName   = 'Revo Uninstaller*'
    fileType       = 'exe'
    url            = $urlTemplate -f $version.Replace('.', '')
    checksum       = '52AEE6DFEF718E36E0081EE05E0E9E0F7ACC0A7829D59C998FAE239EBDF8AE08'
    checksumType   = 'sha256'
    silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
    validExitCodes = @(0, 3010, 1641)
}

Install-ChocolateyPackage @packageArgs
