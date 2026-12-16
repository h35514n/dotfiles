# PowerShell 7 profile for Windows. Approximates shell/zshrc: prompt, vi mode,
# history keys, and the most-used aliases. The $PROFILE shim written by
# windows/setup.ps1 dot-sources this file.

$env:DOTFILES_DIR = Split-Path -Parent $PSScriptRoot
$env:SHELL_CONFIG_DIR = Join-Path $env:DOTFILES_DIR 'shell'

# ----- PATH -----
# windows/bin comes first so its pbcopy/pbpaste shadow the Linux/macOS ones in
# shell/utils. shell/git holds the git-* subcommand scripts.
& {
  $prepend = @(
    (Join-Path $env:DOTFILES_DIR 'windows\bin')
    (Join-Path $env:DOTFILES_DIR 'bin')
    (Join-Path $env:SHELL_CONFIG_DIR 'git')
    (Join-Path $env:SHELL_CONFIG_DIR 'utils')
  )
  $current = $env:PATH -split [IO.Path]::PathSeparator | Where-Object { $_ -and $_ -notin $prepend }
  $env:PATH = (@($prepend) + @($current)) -join [IO.Path]::PathSeparator
}

# ----- Environment -----
$env:EDITOR = 'vim'
$env:PAGER = 'less'
$env:LESS = ' --no-init --RAW-CONTROL-CHARS --quit-if-one-screen '
$env:VIRTUAL_ENV_DISABLE_PROMPT = '1'  # The prompt colors the directory instead.

# ----- Aliases and functions -----
function l   { Get-ChildItem @args }
function la  { Get-ChildItem -Force @args }
function ll  { Get-ChildItem @args | Format-Table -AutoSize Mode, LastWriteTime, Length, Name }
function lla { Get-ChildItem -Force @args | Format-Table -AutoSize Mode, LastWriteTime, Length, Name }
function ..  { Set-Location ..; Get-ChildItem }
function ... { Set-Location ../..; Get-ChildItem }

# Create a directory (spaces become hyphens) and cd into it.
Remove-Item Alias:md -Force -ErrorAction SilentlyContinue
function md {
  $name = ($args -join ' ') -replace ' ', '-'
  New-Item -ItemType Directory -Force -Path $name | Out-Null
  Set-Location $name
}

function vi  { vim -u (Join-Path $env:DOTFILES_DIR 'vim\vimrc.minimal.vim') @args }
function vin { vim -u NONE @args }

function pbcopy  { $input | Set-Clipboard }
function pbpaste { Get-Clipboard }

# Git for Windows' bash, not WSL's bash.exe in System32.
function Get-GitBash {
  if (-not $global:DotfilesGitBash) {
    $git = Get-Command git -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    $candidate = if ($git) { Join-Path (Split-Path (Split-Path $git.Source)) 'bin\bash.exe' }
    $global:DotfilesGitBash = if ($candidate -and (Test-Path $candidate)) { $candidate } else { 'bash' }
  }
  $global:DotfilesGitBash
}

# bin/repositories-update is an extensionless bash script, so run it with bash.
function repositories-update {
  & (Get-GitBash) (Join-Path $env:DOTFILES_DIR 'bin/repositories-update') @args
}

# Port of shell/git/g: with no arguments, show short status. Otherwise prefer a
# git-<subcommand> script from shell/git over the built-in subcommand.
function g {
  if ($args.Count -eq 0) {
    git status --short --branch
    return
  }
  $script = Join-Path $env:SHELL_CONFIG_DIR "git\git-$($args[0])"
  if (Test-Path -LiteralPath $script -PathType Leaf) {
    & (Get-GitBash) $script @($args | Select-Object -Skip 1)
  } else {
    git @args
  }
}

# ----- Prompt -----
# Port of gitstatus_prompt_update in shell/zshrc:
#   [user@host on SSH]
#   <cwd leaf, blue (orange in a virtualenv)> <branch, colored by state> %
$global:DotfilesPromptColor = @{
  red    = "`e[31m"
  green  = "`e[32m"
  yellow = "`e[33m"
  blue   = "`e[34m"
  violet = "`e[35m"
  orange = "`e[38;5;208m"
  gray   = "`e[38;5;246m"
  reset  = "`e[0m"
}

$global:DotfilesPromptSymbol = if (
  ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
) { '#' } else { '%' }

# Returns the colored branch segment, or '' outside a work tree. Priority
# matches zsh: conflicts > staged/unstaged > untracked > ahead/behind > clean.
# --ignore-submodules=dirty skips scanning submodule work trees, which is slow
# on Windows. A submodule that points at a new commit still counts as a change.
function Get-PromptGitSegment {
  $lines = git --no-optional-locks status --porcelain=v2 --branch --ignore-submodules=dirty 2>$null
  if ($LASTEXITCODE -ne 0 -or -not $lines) { return '' }

  $oid = ''; $head = ''; $diverged = $false
  $conflicted = $false; $changed = $false; $untracked = $false
  foreach ($line in $lines) {
    switch -Regex ($line) {
      '^# branch\.oid (\S+)'         { $oid = $Matches[1] }
      '^# branch\.head (\S+)'        { $head = $Matches[1] }
      '^# branch\.ab \+(\d+) -(\d+)' { $diverged = ($Matches[1] -ne '0' -or $Matches[2] -ne '0') }
      '^u '                          { $conflicted = $true }
      '^[12] '                       { $changed = $true }
      '^\? '                         { $untracked = $true }
    }
  }

  $color = if ($conflicted) { 'violet' }
           elseif ($changed) { 'red' }
           elseif ($untracked) { 'gray' }
           elseif ($diverged) { 'yellow' }
           else { 'green' }
  $branch = if ($head -eq '(detached)') { '@' + $oid.Substring(0, [Math]::Min(10, $oid.Length)) } else { $head }
  "$($DotfilesPromptColor[$color])$branch "
}

function prompt {
  $lastExit = $global:LASTEXITCODE
  $c = $DotfilesPromptColor
  $location = $ExecutionContext.SessionState.Path.CurrentLocation
  $path = $location.ProviderPath

  $homeDir = $HOME.TrimEnd('\')
  $tilde = if ($path -eq $homeDir) { '~' }
           elseif ($path.StartsWith("$homeDir\", [StringComparison]::OrdinalIgnoreCase)) { '~' + $path.Substring($homeDir.Length) }
           else { $path }
  $leaf = if ($tilde -eq '~') { '~' } else { Split-Path -Leaf $path }
  if (-not $leaf) { $leaf = $path }

  $Host.UI.RawUI.WindowTitle = $tilde

  $out = "`e[5 q"  # Beam cursor: each new command line starts in insert mode.
  if ($env:SSH_CONNECTION) { $out += "$($c.gray)$env:USERNAME@$env:COMPUTERNAME$($c.reset)`n" }
  $dirColor = if ($env:VIRTUAL_ENV) { $c.orange } else { $c.blue }
  $out += "$dirColor$leaf$($c.reset) "
  if ($location.Provider.Name -eq 'FileSystem') { $out += Get-PromptGitSegment }
  $out += "$($c.reset)$DotfilesPromptSymbol "

  $global:LASTEXITCODE = $lastExit
  $out
}

# ----- Line editing (PSReadLine) -----
if ($Host.Name -eq 'ConsoleHost' -and (Get-Module -ListAvailable PSReadLine)) {
  Import-Module PSReadLine

  Set-PSReadLineOption `
    -EditMode Vi `
    -ViModeIndicator Script `
    -ViModeChangeHandler {
      # Block cursor in command mode, beam cursor in insert mode.
      if ($args[0] -eq 'Command') { [Console]::Write("`e[1 q") } else { [Console]::Write("`e[5 q") }
    } `
    -HistoryNoDuplicates `
    -HistorySearchCursorMovesToEnd `
    -MaximumHistoryCount 50000 `
    -Colors @{ InlinePrediction = "`e[38;2;92;99;112m" }  # Same gray as ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE.

  # Prefix history search, as up/down-line-or-beginning-search in zsh.
  foreach ($mode in 'Insert', 'Command') {
    Set-PSReadLineKeyHandler -ViMode $mode -Key UpArrow   -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -ViMode $mode -Key DownArrow -Function HistorySearchForward
    Set-PSReadLineKeyHandler -ViMode $mode -Chord Ctrl+p  -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -ViMode $mode -Chord Ctrl+n  -Function HistorySearchForward
    Set-PSReadLineKeyHandler -ViMode $mode -Chord Ctrl+r  -Function ReverseSearchHistory
  }
  Remove-Variable mode

  # Emacs-style motions in insert mode, as the viins bindings in zsh.
  Set-PSReadLineKeyHandler -ViMode Insert -Chord Ctrl+a -Function BeginningOfLine
  Set-PSReadLineKeyHandler -ViMode Insert -Chord Ctrl+e -Function EndOfLine
  Set-PSReadLineKeyHandler -ViMode Insert -Chord Ctrl+b -Function BackwardChar
  Set-PSReadLineKeyHandler -ViMode Insert -Chord Ctrl+f -Function ForwardChar
  Set-PSReadLineKeyHandler -ViMode Insert -Chord Ctrl+k -Function KillLine
}

# ----- Machine-local overrides (untracked) -----
if (Test-Path (Join-Path $env:DOTFILES_DIR 'locals\config\powershell\profile.ps1')) {
  . (Join-Path $env:DOTFILES_DIR 'locals\config\powershell\profile.ps1')
}
