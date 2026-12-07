# Links this repo's mods\ folder into Defilade's user-data mods folder,
# which DefiladeSE also loads from. It lives in %APPDATA%, outside the Steam
# install, so "Verify integrity of game files" never touches it.
# Uses a directory junction: no admin rights needed. Safe to re-run.

$repoMods = Join-Path $PSScriptRoot 'mods'
$target   = Join-Path $env:APPDATA 'Godot\app_userdata\Defilade\mods'

if (Test-Path $target) {
    $item = Get-Item $target -Force
    if ($item.LinkType -eq 'Junction' -and $item.Target -contains $repoMods) {
        Write-Host "Already linked: $target -> $repoMods"
        return
    }
    Write-Error "$target already exists and is not a link to this repo. Move it aside first."
    return
}

New-Item -ItemType Junction -Path $target -Target $repoMods | Out-Null
Write-Host "Linked: $target -> $repoMods"
