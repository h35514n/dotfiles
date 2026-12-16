#Requires -Version 7
<#
.SYNOPSIS
  Sets up PowerShell, git, and Vim on Windows to use this dotfiles repo.

.DESCRIPTION
  Writes small shim files at the Windows config paths. Each shim only points at
  a file in the repo, so edits in the repo take effect directly. Safe to re-run:
  it changes only what is missing or out of date.

  - $PROFILE        dot-sources windows/profile.ps1
  - ~/.gitconfig    includes config/git/config, then windows/gitconfig
  - ~/.config/vim   junction to vim/
  - ~/.local/share/vim/vim-plug/autoload
                    junction to vim/share/vim-plug/
  - ~/_vimrc        sources windows/vimrc

.PARAMETER SkipTools
  Do not install missing tools (vim, fzf, delta, less) with scoop.

.PARAMETER SkipPlugins
  Do not run :PlugInstall.
#>
[CmdletBinding()]
param(
  [switch]$SkipTools,
  [switch]$SkipPlugins
)

$ErrorActionPreference = 'Stop'

$Marker = 'Managed by dotfiles windows/setup.ps1.'
$DotfilesDir = Join-Path $HOME '.dotfiles'
$RepoDir = Split-Path -Parent $PSScriptRoot

function Write-Step([string]$Message) { Write-Host "==> $Message" -ForegroundColor Cyan }
function Write-Done([string]$Message) { Write-Host "    $Message" }

# Writes a shim file. Leaves a matching file alone, overwrites an earlier shim,
# and backs up any other non-empty file first.
function Set-ShimFile([string]$Path, [string]$Content) {
  if (Test-Path -LiteralPath $Path) {
    $existing = Get-Content -LiteralPath $Path -Raw
    if ($existing -eq $Content) { Write-Done "ok: $Path"; return }
    if ($existing -and $existing.Trim() -and -not $existing.Contains($Marker)) {
      $backup = "$Path.bak.$(Get-Date -Format yyyyMMddHHmmss)"
      Move-Item -LiteralPath $Path -Destination $backup
      Write-Done "backed up: $backup"
    }
  } else {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Path) | Out-Null
  }
  Set-Content -LiteralPath $Path -Value $Content -NoNewline -Encoding utf8NoBOM
  Write-Done "wrote: $Path"
}

# Initializes a submodule only if it is empty. A full `submodule update` would
# move submodule HEADs that already have local work.
function Initialize-Submodule([string]$Path, [string]$Probe) {
  if (Test-Path -LiteralPath (Join-Path $DotfilesDir $Probe)) { Write-Done "ok: $Path"; return }
  git -C $DotfilesDir submodule update --init $Path
  if ($LASTEXITCODE -ne 0) { throw "git submodule update failed for $Path" }
  Write-Done "initialized: $Path"
}

# 1. Location
# config/git/config and the shims refer to ~/.dotfiles by path.
Write-Step 'Checking repo location'
if ($RepoDir.TrimEnd('\') -ne $DotfilesDir) {
  throw "This repo is at $RepoDir. Move or clone it to $DotfilesDir, then run $DotfilesDir\windows\setup.ps1."
}
Write-Done "ok: $DotfilesDir"

# 2. Submodules
Write-Step 'Checking submodules'
Initialize-Submodule 'shell' 'shell\git\g'
Initialize-Submodule 'vim' 'vim\vimrc'
Initialize-Submodule 'vim/share/vim-plug' 'vim\share\vim-plug\plug.vim'

# 3. Tools
if (-not $SkipTools) {
  Write-Step 'Checking tools'
  $missing = @('vim', 'fzf', 'delta', 'less') | Where-Object {
    -not (Test-Path (Join-Path $HOME "scoop\shims\$_.exe")) -and -not (Get-Command $_ -ErrorAction SilentlyContinue)
  }
  if (-not $missing) {
    Write-Done 'ok: vim fzf delta less'
  } elseif (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
    Write-Warning "Install scoop (https://scoop.sh), then run: scoop install $($missing -join ' ')"
  } else {
    # A GH_TOKEN meant for another GitHub host makes scoop's github.com
    # downloads fail with 401. Public release downloads need no token.
    $ghToken = $env:GH_TOKEN
    Remove-Item Env:GH_TOKEN -ErrorAction SilentlyContinue
    try { scoop install @missing } finally { if ($ghToken) { $env:GH_TOKEN = $ghToken } }
    if ($LASTEXITCODE -ne 0) { throw "scoop install failed: $($missing -join ' ')" }
  }
}

# 4. PowerShell profile
Write-Step 'Writing PowerShell profile shim'
Set-ShimFile $PROFILE.CurrentUserCurrentHost @"
# $Marker
# Edit ~/.dotfiles/windows/profile.ps1 instead.
if (Test-Path (Join-Path `$HOME '.dotfiles\windows\profile.ps1')) {
  . (Join-Path `$HOME '.dotfiles\windows\profile.ps1')
}

"@

# 5. Git
# pwsh expands a leading ~ in native command arguments, so write absolute paths
# and compare normalized forms.
Write-Step 'Adding git includes to ~/.gitconfig'
function ConvertTo-GitPath([string]$Path) {
  ($Path -replace '^~', $HOME -replace '\\+', '/').ToLowerInvariant()
}
$includes = @(git config --global --get-all include.path) | ForEach-Object { ConvertTo-GitPath $_ }
foreach ($relative in 'config/git/config', 'windows/gitconfig') {
  $include = "$DotfilesDir/$relative" -replace '\\', '/'
  if ((ConvertTo-GitPath $include) -in $includes) {
    Write-Done "ok: $include"
  } else {
    git config --global --add include.path $include
    if ($LASTEXITCODE -ne 0) { throw "git config failed for $include" }
    Write-Done "added: $include"
  }
}

# 6. Vim
# Junctions need no symlink privilege.
function Set-Junction([string]$Link, [string]$Target) {
  $item = Get-Item -LiteralPath $Link -Force -ErrorAction SilentlyContinue
  if (-not $item) {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Link) | Out-Null
    New-Item -ItemType Junction -Path $Link -Target $Target | Out-Null
    Write-Done "linked: $Link -> $Target"
  } elseif ($item.LinkType -eq 'Junction' -and $item.Target -eq $Target) {
    Write-Done "ok: $Link -> $Target"
  } else {
    Write-Warning "$Link already exists and is not a junction to $Target. Move it aside and re-run."
  }
}

Write-Step 'Linking Vim config'
Set-Junction (Join-Path $HOME '.config\vim') (Join-Path $DotfilesDir 'vim')
# Real autoload/plug.vim for windows/vimrc, in place of the symlink stub.
Set-Junction (Join-Path $HOME '.local\share\vim\vim-plug\autoload') (Join-Path $DotfilesDir 'vim\share\vim-plug')

Set-ShimFile (Join-Path $HOME '_vimrc') @"
" $Marker
" Edit ~/.dotfiles/windows/vimrc instead.
if filereadable(expand('~/.dotfiles/windows/vimrc'))
  source ~/.dotfiles/windows/vimrc
endif

"@

# 7. Vim plugins
$vim = Get-Command vim -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $SkipPlugins -and $vim) {
  Write-Step 'Installing Vim plugins'
  $pluggedDir = Join-Path $HOME '.local\share\vim\plugged'
  $before = @(Get-ChildItem -Directory $pluggedDir -ErrorAction SilentlyContinue).Count
  & $vim.Source -N -E -s -u (Join-Path $HOME '_vimrc') -c 'PlugInstall --sync' -c 'qall!'
  $after = @(Get-ChildItem -Directory $pluggedDir -ErrorAction SilentlyContinue).Count
  Write-Done "plugins: $after installed ($($after - $before) new)"
}

Write-Step 'Done. Open a new PowerShell window to load the profile.'
