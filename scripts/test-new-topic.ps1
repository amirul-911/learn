Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repo = Split-Path -Parent $PSScriptRoot
$creator = Join-Path $PSScriptRoot 'new-topic.ps1'
$failures = New-Object System.Collections.Generic.List[string]

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) {
        $failures.Add($Message)
    }
}

function New-Fixture {
    $dir = Join-Path ([System.IO.Path]::GetTempPath()) ('learn-test-' + [guid]::NewGuid().ToString('n'))
    New-Item -ItemType Directory -Path $dir | Out-Null
    Copy-Item -LiteralPath (Join-Path $repo 'templates') -Destination (Join-Path $dir 'templates') -Recurse
    Copy-Item -LiteralPath (Join-Path $repo 'index.md') -Destination (Join-Path $dir 'index.md')
    New-Item -ItemType Directory -Path (Join-Path $dir 'topics') | Out-Null
    return $dir
}

function Invoke-Creator {
    param([string]$Fixture, [string[]]$Arguments)
    $code = 1
    $output = ''
    try {
        $output = (& $creator @Arguments -Root $Fixture 2>&1 | Out-String)
        $code = $LASTEXITCODE
    } catch {
        $code = 1
        $output = $_.Exception.Message
    }
    if ($null -eq $code) {
        $code = 1
    }
    return @{
        Code = $code
        Output = $output
    }
}

$templateBefore = Get-FileHash -LiteralPath (Join-Path $repo 'templates\topic\README.md')
$indexBefore = Get-FileHash -LiteralPath (Join-Path $repo 'index.md')

# A normal title creates the folder, fills the title, and adds one index row.
$fx = New-Fixture
$result = Invoke-Creator $fx @('Hash maps')
$topic = Join-Path $fx 'topics\hash-maps'
$readme = if (Test-Path -LiteralPath (Join-Path $topic 'README.md')) { [System.IO.File]::ReadAllText((Join-Path $topic 'README.md')) } else { '' }
$index = [System.IO.File]::ReadAllText((Join-Path $fx 'index.md'))
$rowCount = ([regex]::Matches($index, '(?m)^\| hash-maps \|')).Count
Assert-True ($result.Code -eq 0) 'Hash maps should succeed'
Assert-True (Test-Path -LiteralPath (Join-Path $topic 'README.md')) 'Hash maps README missing'
Assert-True (Test-Path -LiteralPath (Join-Path $topic 'log.md')) 'Hash maps log missing'
Assert-True (Test-Path -LiteralPath (Join-Path $topic 'questions.md')) 'Hash maps questions missing'
Assert-True ($readme.Contains('# Hash maps')) 'Title was not written into the topic README'
Assert-True ($readme.Contains('Slug: hash-maps')) 'Slug was not written into the topic README'
Assert-True (-not $readme.Contains('{{TITLE}}')) 'Placeholder left in the topic README'
Assert-True ($rowCount -eq 1) 'Index should contain one hash-maps row'

# Running the same title again must not rewrite notes or add a second row.
$before = Get-FileHash -LiteralPath (Join-Path $topic 'README.md')
$again = Invoke-Creator $fx @('Hash maps')
$after = Get-FileHash -LiteralPath (Join-Path $topic 'README.md')
$index = [System.IO.File]::ReadAllText((Join-Path $fx 'index.md'))
$rowCount = ([regex]::Matches($index, '(?m)^\| hash-maps \|')).Count
Assert-True ($again.Code -ne 0) 'Duplicate title should fail'
Assert-True ($before.Hash -eq $after.Hash) 'Duplicate run changed the existing README'
Assert-True ($rowCount -eq 1) 'Duplicate run added another index row'

# Unsafe filename characters are removed from the slug. The original title is kept.
$fx2 = New-Fixture
$odd = Invoke-Creator $fx2 @('foo/bar:baz?')
$oddReadmePath = Join-Path $fx2 'topics\foo-bar-baz\README.md'
$oddReadme = if (Test-Path -LiteralPath $oddReadmePath) { [System.IO.File]::ReadAllText($oddReadmePath) } else { '' }
Assert-True ($odd.Code -eq 0) 'Sanitized title should succeed'
Assert-True (Test-Path -LiteralPath $oddReadmePath) 'Sanitized folder was not created'
Assert-True ($oddReadme.Contains('# foo/bar:baz?')) 'Original title was not preserved'

# Empty and blank titles create nothing.
$fx3 = New-Fixture
$empty = Invoke-Creator $fx3 @('')
$blank = Invoke-Creator $fx3 @('   ')
$created = @(Get-ChildItem -LiteralPath (Join-Path $fx3 'topics') -Force)
$index3 = [System.IO.File]::ReadAllText((Join-Path $fx3 'index.md'))
Assert-True ($empty.Code -ne 0) 'Empty title should fail'
Assert-True ($blank.Code -ne 0) 'Blank title should fail'
Assert-True ($created.Count -eq 0) 'Empty title created a topic folder'
Assert-True ($index3 -eq [System.IO.File]::ReadAllText((Join-Path $repo 'index.md'))) 'Empty title changed the index'

# Windows reserved device names get a suffix.
$fx4 = New-Fixture
$reserved = Invoke-Creator $fx4 @('CON')
$reservedNames = @(Get-ChildItem -LiteralPath (Join-Path $fx4 'topics') -Directory | ForEach-Object { $_.Name })
Assert-True ($reserved.Code -eq 0) 'Reserved name should succeed with a suffix'
Assert-True ($reservedNames -contains 'con-topic') 'Reserved name was not suffixed'
Assert-True ($reservedNames -notcontains 'con') 'Reserved device name was used as a folder'

$templateAfter = Get-FileHash -LiteralPath (Join-Path $repo 'templates\topic\README.md')
$indexAfter = Get-FileHash -LiteralPath (Join-Path $repo 'index.md')
Assert-True ($templateBefore.Hash -eq $templateAfter.Hash) 'Template changed during tests'
Assert-True ($indexBefore.Hash -eq $indexAfter.Hash) 'Project index changed during tests'

if ($failures.Count -gt 0) {
    $failures | ForEach-Object { [Console]::Error.WriteLine($_) }
    exit 1
}

Write-Output 'All new-topic checks passed.'
exit 0
