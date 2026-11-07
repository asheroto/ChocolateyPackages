$ErrorActionPreference = 'Stop'

$version = '2.7.2'

# Each release lives in its own CDN folder (ruf272 for 2.7.2), so older package versions keep downloading the build they were checksummed against.
# Named urlTemplate so the updater's url replacement does not overwrite it with the unversioned download link.
$urlTemplate = 'https://revouninstaller.b-cdn.net/ruf{0}/revosetup.exe'

$packageArgs = @{
    packageName    = 'revo-uninstaller'
    softwareName   = 'Revo Uninstaller*'
    fileType       = 'exe'
    url            = $urlTemplate -f $version.Replace('.', '')
    checksum       = '2DDEA619387AA1F12A03FBE9D283CE5F65F900085C419C2F615D3C7273A3A509'
    checksumType   = 'sha256'
    silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
    validExitCodes = @(0, 3010, 1641)
}

Install-ChocolateyPackage @packageArgs
