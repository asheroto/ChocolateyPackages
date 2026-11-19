$ErrorActionPreference = 'Stop'

$packageArgs = @{
    packageName    = 'fxsound'
    fileType       = 'exe'
    file           = "$(Split-Path $MyInvocation.MyCommand.Definition)\fxsound_setup.exe" # URL: https://github.com/fxsound2/fxsound-app/releases/download/latest/fxsound_setup.exe
    checksum       = '3E4C6AEAD03E1DD9F093DE4FF9842B8D7ED9487F8B033A87C3AB83E5F65CA710'
    checksumType   = 'sha256'
    silentArgs     = '/exenoui /qn /norestart'
    validExitCodes = @(0)
    softwareName   = 'FxSound*'
}

Install-ChocolateyInstallPackage @packageArgs