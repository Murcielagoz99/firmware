param(
    [Parameter(Mandatory = $true)]
    [string]$GitHubUsername
)

$ErrorActionPreference = "Stop"

Set-Location "p:\Github Forks\firmware"

$branch = "rak4631-ethgw-reliability-fix"
$tag = "v2.7.15.567b8ea-rak4631-ethgw-reliability-patch1"
$releaseTitle = "RAK4631 eth_gw reliability patch for v2.7.15.567b8ea"
$releaseDir = ".\release\rak4631_ethgw_v2.7.15.567b8ea"

if (-not (Test-Path "$releaseDir\RELEASE_NOTES.md")) {
    throw "Release notes missing at $releaseDir\RELEASE_NOTES.md"
}

if (-not (Test-Path "$releaseDir\firmware-rak4631_eth_gw-v2.7.15.567b8ea-patched.uf2")) {
    throw "UF2 artifact missing in release directory"
}

if (-not (Test-Path "$releaseDir\firmware-rak4631_eth_gw-v2.7.15.567b8ea-patched.zip")) {
    throw "ZIP artifact missing in release directory"
}

if (-not (Test-Path "$releaseDir\CHECKSUMS.txt")) {
    throw "CHECKSUMS.txt missing in release directory"
}

$forkUrl = "https://github.com/$GitHubUsername/firmware.git"

$hasMyFork = git remote | Select-String -SimpleMatch "myfork"
if (-not $hasMyFork) {
    git remote add myfork $forkUrl
} else {
    git remote set-url myfork $forkUrl
}

git checkout $branch
git push -u myfork $branch

git tag -f $tag
git push myfork $tag --force

gh release create $tag `
  "$releaseDir\firmware-rak4631_eth_gw-v2.7.15.567b8ea-patched.uf2" `
  "$releaseDir\firmware-rak4631_eth_gw-v2.7.15.567b8ea-patched.zip" `
  "$releaseDir\CHECKSUMS.txt" `
  --repo "$GitHubUsername/firmware" `
  --title $releaseTitle `
  --notes-file "$releaseDir\RELEASE_NOTES.md"

Write-Host "Release published to https://github.com/$GitHubUsername/firmware/releases/tag/$tag"
