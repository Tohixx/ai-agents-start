# Ставит общие правила и скиллы для Codex и/или Claude.
# Существующие файлы не перезаписывает. Ничего не скачивает.
#   powershell -ExecutionPolicy Bypass -File .\setup\install.ps1 [-For codex|claude|both] [-Yes]
param(
    [ValidateSet('codex', 'claude', 'both')] [string]$For = 'codex',
    [switch]$Yes,
    [string]$HomeDir = $env:USERPROFILE
)
$ErrorActionPreference = 'Stop'

$rules = Join-Path $PSScriptRoot 'AGENTS.global.md'
$skills = Get-ChildItem (Join-Path $PSScriptRoot 'skills') -Directory

$targets = @()
if ($For -ne 'claude') {
    $codexHome = Join-Path $HomeDir '.codex'
    if ($env:CODEX_HOME -and -not $PSBoundParameters.ContainsKey('HomeDir')) { $codexHome = $env:CODEX_HOME }
    $targets += @{ Rules = Join-Path $codexHome 'AGENTS.md'; Skills = Join-Path $HomeDir '.agents\skills' }
}
if ($For -ne 'codex') {
    $targets += @{ Rules = Join-Path $HomeDir '.claude\CLAUDE.md'; Skills = Join-Path $HomeDir '.claude\skills' }
}

$plan = @()
$skipped = @()
foreach ($t in $targets) {
    $busy = (Test-Path -LiteralPath $t.Rules) -and "$(Get-Content -LiteralPath $t.Rules -Raw)".Trim()
    if ($busy) { $skipped += $t.Rules } else { $plan += @{ From = $rules; To = $t.Rules } }
    foreach ($s in $skills) {
        $to = Join-Path $t.Skills $s.Name
        if (Test-Path -LiteralPath $to) { $skipped += $to } else { $plan += @{ From = $s.FullName; To = $to } }
    }
}

if ($skipped) {
    Write-Host 'Уже есть, не трогаю:'
    $skipped | ForEach-Object { Write-Host "  $_" }
}
if (-not $plan) { Write-Host 'Ставить нечего.'; exit 0 }

Write-Host 'Будет создано:'
$plan | ForEach-Object { Write-Host "  $($_.To)" }

if (-not $Yes) {
    $answer = Read-Host 'Продолжить? [y/N]'
    if ($answer -notmatch '^(y|yes|д|да)$') { Write-Host 'Отменено, ничего не изменено.'; exit 0 }
}

foreach ($p in $plan) {
    New-Item -ItemType Directory -Force (Split-Path $p.To) | Out-Null
    Copy-Item -LiteralPath $p.From -Destination $p.To -Recurse -Force
}
Write-Host "Готово: $($plan.Count). Заполни раздел «Обо мне» в файле правил и начни новый чат."
