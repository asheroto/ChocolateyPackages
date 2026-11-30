[CmdletBinding()] # Enables -Debug parameter for troubleshooting
param ()

Write-Output ("-" * 60)
Write-Output "recuva"
Write-Output ("-" * 60)

# Set vars to the script and the parent path
$ScriptPath = Split-Path -Parent $MyInvocation.MyCommand.Definition
$ParentPath = Split-Path -Parent $ScriptPath

$PackageName = 'recuva'
$AutoPush = $true
$VersionUrl = 'https://www.ccleaner.com/recuva/version-history'
$NuspecPath = Join-Path $ScriptPath "$PackageName.nuspec"
$InstallScriptPath = Join-Path $ScriptPath 'tools\ChocolateyInstall.ps1'

Push-Location $ScriptPath
try {
    # .NET file I/O keeps files as UTF-8 without a BOM, which protects the copyright symbol
    $nuspec = [System.IO.File]::ReadAllText($NuspecPath)
    $CurrentVersion = ([regex]::Match($nuspec, '<version>(.*?)</version>')).Groups[1].Value

    # Latest version from the span with data-qa-id="version-history__latest-version"
    $html = (Invoke-WebRequest -Uri $VersionUrl -UseBasicParsing).Content
    $LatestVersion = ([regex]::Match($html, '<span[^>]*data-qa-id="version-history__latest-version"[^>]*>v([\d\.]+)</span>', 'IgnoreCase')).Groups[1].Value

    Write-Output "Current version: $CurrentVersion"
    Write-Output "Latest version: $LatestVersion"

    if ($CurrentVersion -notmatch '^\d+(\.\d+){1,3}$') {
        throw "Invalid version in nuspec: $CurrentVersion"
    }

    if ($LatestVersion -notmatch '^\d+(\.\d+){1,3}$') {
        throw "Version not found on $VersionUrl (got '$LatestVersion')"
    }

    if ($LatestVersion -eq $CurrentVersion) {
        Write-Output "No update needed."
        return
    }

    # Installer name uses major and minor only, for example 1.54.120 -> rcsetup154.exe
    $parts = $LatestVersion.Split('.')
    $FileUrl = "https://download.ccleaner.com/rcsetup$($parts[0])$($parts[1]).exe"

    # Download the installer and calculate the checksum
    $TempFile = Join-Path $env:TEMP "rcsetup-$LatestVersion.exe"
    Write-Output "Downloading $FileUrl"
    Invoke-WebRequest -Uri $FileUrl -OutFile $TempFile -UseBasicParsing
    $Checksum = (Get-FileHash -Algorithm SHA256 $TempFile).Hash
    Remove-Item $TempFile -Force
    Write-Output "Checksum: $Checksum"

    # Update the nuspec version
    $nuspec = $nuspec -replace '(?<=<version>).*?(?=</version>)', $LatestVersion
    [System.IO.File]::WriteAllText($NuspecPath, $nuspec)
    Write-Output "Updated nuspec to version $LatestVersion"

    # Update the URL, checksum, and version in ChocolateyInstall.ps1
    $install = [System.IO.File]::ReadAllText($InstallScriptPath)
    $install = $install `
        -replace "(?<=Url\s*=\s*')[^']*", $FileUrl `
        -replace "(?<=Checksum\s*=\s*')[^']*", $Checksum `
        -replace "(?<=Version\s*=\s*')[^']*", $LatestVersion
    [System.IO.File]::WriteAllText($InstallScriptPath, $install)
    Write-Output "Updated URL, checksum, and version in ChocolateyInstall.ps1"

    # Delete old nupkg files, then pack
    Get-ChildItem -Path $ScriptPath -Filter "$PackageName.*.nupkg" -File | Remove-Item -Force

    choco pack
    if ($LASTEXITCODE -ne 0) { throw "choco pack failed with exit code $LASTEXITCODE" }

    if ($AutoPush) {
        choco push "$PackageName.$LatestVersion.nupkg"
        if ($LASTEXITCODE -ne 0) { throw "choco push failed with exit code $LASTEXITCODE" }
        $PushNote = "Auto push enabled."
    } else {
        $PushNote = "Auto push NOT enabled."
    }

    # Send alert
    . (Join-Path $ParentPath 'functions.ps1')
    SendAlert -Subject "Recuva Updated" -Message "Recuva has been updated to version $LatestVersion. $PushNote Previous version was $CurrentVersion."
} catch {
    Write-Warning "An error occurred: $_"
} finally {
    Write-Output "Done."
    Pop-Location
}
