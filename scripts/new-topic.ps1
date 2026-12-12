param(
    [Parameter(Mandatory = $true, Position = 0)]
    [AllowEmptyString()]
    [string]$Title,
    [string]$Slug,
    [string]$Root
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Fail {
    param([string]$Message)
    [Console]::Error.WriteLine($Message)
    exit 1
}

function ConvertTo-TopicSlug {
    param([string]$Value)
    $text = $Value.ToLowerInvariant().Trim()
    $text = [regex]::Replace($text, '[\\/:*?"<>|]+', '-')
    $text = [regex]::Replace($text, '[^a-z0-9]+', '-')
    $text = [regex]::Replace($text, '-{2,}', '-')
    $text = $text.Trim('-')
    if ($text.Length -gt 60) {
        $text = $text.Substring(0, 60).Trim('-')
    }
    $reserved = @(
        'con', 'prn', 'aux', 'nul',
        'com1', 'com2', 'com3', 'com4', 'com5', 'com6', 'com7', 'com8', 'com9',
        'lpt1', 'lpt2', 'lpt3', 'lpt4', 'lpt5', 'lpt6', 'lpt7', 'lpt8', 'lpt9'
    )
    if ($reserved -contains $text) {
        $text = "$text-topic"
    }
    return $text
}

if (-not $Root) {
    $Root = Split-Path -Parent $PSScriptRoot
}

$title = $Title.Trim()
if (-not $title -or $title -match '[\r\n]') {
    Fail 'Title is empty.'
}

if ($PSBoundParameters.ContainsKey('Slug')) {
    $slug = ConvertTo-TopicSlug $Slug
} else {
    $slug = ConvertTo-TopicSlug $title
}

if (-not $slug) {
    Fail 'Could not make a folder name from that title. Pass -Slug with letters or numbers.'
}

$topicDir = Join-Path (Join-Path $Root 'topics') $slug
if (Test-Path -LiteralPath $topicDir) {
    Fail "Topic already exists: $topicDir"
}

$templateDir = Join-Path (Join-Path $Root 'templates') 'topic'
if (-not (Test-Path -LiteralPath $templateDir)) {
    Fail "Missing template: $templateDir"
}

$indexPath = Join-Path $Root 'index.md'
if (-not (Test-Path -LiteralPath $indexPath)) {
    Fail "Missing index: $indexPath"
}

New-Item -ItemType Directory -Path $topicDir | Out-Null
$date = Get-Date -Format 'yyyy-MM-dd'
$utf8 = New-Object System.Text.UTF8Encoding $false

Get-ChildItem -LiteralPath $templateDir -File | ForEach-Object {
    $raw = [System.IO.File]::ReadAllText($_.FullName)
    $filled = $raw.Replace('{{TITLE}}', $title).Replace('{{SLUG}}', $slug).Replace('{{DATE}}', $date)
    $filled = $filled.TrimEnd() + "`n"
    $dest = Join-Path $topicDir $_.Name
    [System.IO.File]::WriteAllText($dest, $filled, $utf8)
}

$safeTitle = $title.Replace('|', '\|')
$row = "| $slug | $safeTitle | not started | $date |"
$index = [System.IO.File]::ReadAllText($indexPath)
if (-not $index.EndsWith("`n")) {
    $index += "`n"
}
$pattern = '(?m)^\| ' + [regex]::Escape($slug) + ' \|'
if ($index -notmatch $pattern) {
    $index += $row + "`n"
}
[System.IO.File]::WriteAllText($indexPath, $index, $utf8)

Write-Output "Created $topicDir"
Write-Output "Coach: prompts/master-any-topic-eng.md or prompts/master-any-topic-malay.md"
Write-Output "After the session: prompts/conversation-to-knowledge.md then prompts/save-notes.md with slug $slug"
exit 0
