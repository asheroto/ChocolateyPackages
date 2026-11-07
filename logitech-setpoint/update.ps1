[CmdletBinding()] # Enables -Debug parameter for troubleshooting
param ()

# logitech-setpoint is a virtual package for setpoint, so it has no installer to check.
# Mirror the latest approved setpoint version from the Chocolatey API.

Write-Output ("-" * 60)
Write-Output "logitech-setpoint"
Write-Output ("-" * 60)

# Set vars to the script and the parent path
$ScriptPath = Split-Path -Parent $MyInvocation.MyCommand.Definition
$ParentPath = Split-Path -Parent $ScriptPath

$PackageName = 'logitech-setpoint'
$DependencyId = 'setpoint'
$NuspecPath = Join-Path $ScriptPath "$PackageName.nuspec"
$ApiUrl = "https://community.chocolatey.org/api/v2/Packages()?`$filter=Id eq '$DependencyId' and IsLatestVersion&`$select=Version"

Push-Location $ScriptPath
try {
    # .NET file I/O keeps the nuspec as UTF-8 without a BOM, which protects the copyright symbol
    $content = [System.IO.File]::ReadAllText($NuspecPath)

    # Compare against the dependency pin because the package version can carry a date suffix
    $PinnedVersion = ([regex]::Match($content, "<dependency id=`"$DependencyId`" version=`"\[([^\]]+)\]`"")).Groups[1].Value
    $LatestVersion = (Invoke-RestMethod -Uri $ApiUrl -UseBasicParsing).properties.Version

    Write-Output "Pinned $DependencyId version: $PinnedVersion"
    Write-Output "Latest $DependencyId version: $LatestVersion"

    if ($PinnedVersion -notmatch '^\d+(\.\d+){1,3}$') {
        throw "Invalid pinned version: $PinnedVersion"
    }

    if ($LatestVersion -notmatch '^\d+(\.\d+){1,3}$') {
        throw "Invalid version from the Chocolatey API: $LatestVersion"
    }

    if ($LatestVersion -eq $PinnedVersion) {
        Write-Output "No update needed."
        return
    }

    # Update the package version and the dependency version
    $content = $content -replace '(?<=<version>).*?(?=</version>)', $LatestVersion
    $content = $content -replace "<dependency id=`"$DependencyId`"[^/]*/>", "<dependency id=`"$DependencyId`" version=`"[$LatestVersion]`" />"
    [System.IO.File]::WriteAllText($NuspecPath, $content)
    Write-Output "Updated to version $LatestVersion"

    # Delete old nupkg files, then pack and push
    Get-ChildItem -Path $ScriptPath -Filter "$PackageName.*.nupkg" -File | Remove-Item -Force

    choco pack
    if ($LASTEXITCODE -ne 0) { throw "choco pack failed with exit code $LASTEXITCODE" }

    choco push "$PackageName.$LatestVersion.nupkg"
    if ($LASTEXITCODE -ne 0) { throw "choco push failed with exit code $LASTEXITCODE" }

    # Send alert
    . (Join-Path $ParentPath 'functions.ps1')
    SendAlert -Subject "Logitech SetPoint Updated" -Message "Logitech SetPoint has been updated to version $LatestVersion. Auto push enabled."
} catch {
    Write-Warning "An error occurred: $_"
} finally {
    Write-Output "Done."
    Pop-Location
}
