<#
context-rot-kit installer (Windows PowerShell 5.1+ and PowerShell 7+)

Installs or uninstalls the skills in ./skills for supported hosts.

Usage:
  .\install.ps1 -Target all -DryRun
  .\install.ps1 -Target all
  .\install.ps1 -Target dsh
  .\install.ps1 -Target dsh -DshNative        # installs to ~/.dsh/skills instead of ~/.agents/skills
  .\install.ps1 -Target trae,antigravity
  .\install.ps1 -Target project -ProjectRoot .
  .\install.ps1 -Target workbuddy             # writes dist/workbuddy/*.zip for upload
  .\install.ps1 -Target codex -Uninstall      # removes installed kit skills from target

Targets: all | dsh | codex | trae | antigravity | workbuddy-cli | workbuddy | project
Project mode writes:
  <root>/.agents/skills        (DSH, Codex, Antigravity; Trae in some versions)
  <root>/.trae/skills          (Trae)
  <root>/.codebuddy/skills     (WorkBuddy Code CLI / CodeBuddy)

Use -Force to overwrite already installed skills. Nothing outside the listed
targets is touched.
#>
#requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateSet('all', 'dsh', 'codex', 'trae', 'antigravity', 'workbuddy-cli', 'workbuddy', 'project')]
    [string[]]$Target = @('all'),

    [string]$ProjectRoot = (Get-Location).Path,

    [switch]$DshNative,

    [switch]$Uninstall,

    [switch]$DryRun,

    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$KitRoot = $PSScriptRoot
$SkillsRoot = Join-Path $KitRoot 'skills'
$HomeDir = if ($HOME) { $HOME } else { $env:USERPROFILE }

if ([string]::IsNullOrWhiteSpace($HomeDir)) {
    throw 'Cannot determine user home directory ($HOME and $env:USERPROFILE are empty).'
}
if (-not (Test-Path -LiteralPath $SkillsRoot)) {
    throw "skills/ not found under $KitRoot"
}

function Get-SkillDirs {
    @(Get-ChildItem -LiteralPath $SkillsRoot -Directory | Sort-Object Name)
}

function Assert-Skill {
    param([System.IO.DirectoryInfo]$Dir)

    $skillFile = Join-Path $Dir.FullName 'SKILL.md'
    if (-not (Test-Path -LiteralPath $skillFile)) {
        throw "missing SKILL.md: $($Dir.FullName)"
    }
    $lines = Get-Content -LiteralPath $skillFile -Encoding utf8
    if ($lines.Count -lt 3 -or $lines[0].Trim() -ne '---') {
        throw "missing YAML frontmatter opening '---': $skillFile"
    }
    $endIdx = -1
    for ($i = 1; $i -lt $lines.Count; $i++) {
        if ($lines[$i].Trim() -eq '---') { $endIdx = $i; break }
    }
    if ($endIdx -lt 0) {
        throw "unterminated YAML frontmatter (missing closing '---'): $skillFile"
    }
    $fm = $lines[1..($endIdx - 1)]
    $nameLine = $fm | Where-Object { $_ -match '^name:\s*\S' } | Select-Object -First 1
    $descLine = $fm | Where-Object { $_ -match '^description:\s*\S' } | Select-Object -First 1
    if (-not $nameLine) { throw "missing 'name:' frontmatter: $skillFile" }
    if (-not $descLine) { throw "missing 'description:' frontmatter: $skillFile" }

    $name = ($nameLine -replace '^name:\s*', '').Trim().Trim('"', "'")
    if ($name -ne $Dir.Name) {
        throw "frontmatter name '$name' does not match folder '$($Dir.Name)'"
    }
}

function Resolve-TargetDir {
    param([string]$Kind)
    switch ($Kind) {
        'dsh'           { if ($DshNative) { Join-Path $HomeDir '.dsh/skills' } else { Join-Path $HomeDir '.agents/skills' } }
        'codex'         { Join-Path $HomeDir '.agents/skills' }
        'trae'          { Join-Path $HomeDir '.trae/skills' }
        'antigravity'   { Join-Path $HomeDir '.gemini/config/skills' }
        'workbuddy-cli' { Join-Path $HomeDir '.codebuddy/skills' }
        default         { throw "unknown target: $Kind" }
    }
}

function Install-SkillsTo {
    param(
        [string]$Dir,
        [System.IO.DirectoryInfo[]]$Skills
    )
    if ($DryRun) {
        Write-Host ("[dry-run] install {0} skill(s) -> {1}" -f $Skills.Count, $Dir)
        return
    }
    New-Item -ItemType Directory -Force -Path $Dir | Out-Null
    foreach ($skill in $Skills) {
        $dest = Join-Path $Dir $skill.Name
        if (Test-Path -LiteralPath $dest) {
            if (-not $Force) {
                Write-Warning "skip existing: $dest (use -Force to overwrite)"
                continue
            }
            Remove-Item -LiteralPath $dest -Recurse -Force
        }
        Copy-Item -LiteralPath $skill.FullName -Destination $dest -Recurse
        Write-Host "installed $($skill.Name) -> $dest"
    }
}

function Uninstall-SkillsFrom {
    param(
        [string]$Dir,
        [System.IO.DirectoryInfo[]]$Skills,
        [string[]]$TargetLabels
    )
    $sharedAgentsDir = Join-Path $HomeDir '.agents/skills'
    if (($Dir -eq $sharedAgentsDir) -and ($TargetLabels.Count -eq 1) -and ($TargetLabels[0] -in @('dsh', 'codex'))) {
        Write-Warning "Note: $Dir is shared by both DSH and Codex; removing skills here affects both hosts."
    }
    foreach ($skill in $Skills) {
        $dest = Join-Path $Dir $skill.Name
        if (-not (Test-Path -LiteralPath $dest)) {
            continue
        }
        if ($DryRun) {
            Write-Host "[dry-run] remove $dest"
            continue
        }
        Remove-Item -LiteralPath $dest -Recurse -Force
        Write-Host "removed $($skill.Name) <- $dest"
    }
}

function Export-WorkBuddyZips {
    param([System.IO.DirectoryInfo[]]$Skills)
    $outDir = Join-Path $KitRoot 'dist/workbuddy'
    if ($Uninstall) {
        foreach ($skill in $Skills) {
            $zip = Join-Path $outDir ("{0}.zip" -f $skill.Name)
            if (Test-Path -LiteralPath $zip) {
                if ($DryRun) { Write-Host "[dry-run] remove $zip" }
                else { Remove-Item -LiteralPath $zip -Force; Write-Host "removed $zip" }
            }
        }
        return
    }
    if ($DryRun) {
        Write-Host ("[dry-run] {0} WorkBuddy zip(s) -> {1}" -f $Skills.Count, $outDir)
        return
    }
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null

    foreach ($skill in $Skills) {
        $zipPath = Join-Path $outDir ("{0}.zip" -f $skill.Name)
        if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force }
        $baseFull = [System.IO.Path]::GetFullPath($skill.FullName).TrimEnd('\', '/')
        $archive = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
        try {
            $files = Get-ChildItem -LiteralPath $skill.FullName -Recurse -File |
                Where-Object {
                    $rel = [System.IO.Path]::GetFullPath($_.FullName).Substring($baseFull.Length + 1)
                    -not (($rel -split '[\\/]') | Where-Object { $_.StartsWith('.') })
                } |
                Sort-Object FullName
            foreach ($file in $files) {
                $relPath = [System.IO.Path]::GetFullPath($file.FullName).Substring($baseFull.Length + 1) -replace '\\', '/'
                [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                    $archive,
                    $file.FullName,
                    $relPath,
                    [System.IO.Compression.CompressionLevel]::Optimal
                ) | Out-Null
            }
        }
        finally {
            $archive.Dispose()
        }
        Write-Host "zip -> $zipPath"
    }
}

# --- validate source -------------------------------------------------------
$skills = Get-SkillDirs
if ($skills.Count -eq 0) { throw 'no skills found under skills/' }
foreach ($skill in $skills) { Assert-Skill -Dir $skill }
Write-Host ("source: {0} skill(s) under {1}" -f $skills.Count, $SkillsRoot)

# --- expand targets ---------------------------------------------------------
$expanded = [System.Collections.Generic.List[string]]::new()
foreach ($item in $Target) {
    if ($item -eq 'all') {
        foreach ($t in @('dsh', 'codex', 'trae', 'antigravity', 'workbuddy-cli', 'workbuddy')) { $expanded.Add($t) }
    }
    else {
        $expanded.Add($item)
    }
}
$expanded = @($expanded | Select-Object -Unique)

if (($expanded -contains 'project') -and [string]::IsNullOrWhiteSpace($ProjectRoot)) {
    throw '-ProjectRoot cannot be empty when -Target includes project.'
}

# --- project mode -----------------------------------------------------------
if ($expanded -contains 'project') {
    $projectDirs = @(
        (Join-Path $ProjectRoot '.agents/skills'),
        (Join-Path $ProjectRoot '.trae/skills'),
        (Join-Path $ProjectRoot '.codebuddy/skills')
    )
    foreach ($dir in $projectDirs) {
        if ($Uninstall) {
            Uninstall-SkillsFrom -Dir $dir -Skills $skills -TargetLabels @('project')
        }
        else {
            Install-SkillsTo -Dir $dir -Skills $skills
        }
    }
    $expanded = @($expanded | Where-Object { $_ -ne 'project' })
}

# --- user-level targets, deduplicated by resolved directory -----------------
$byDir = [ordered]@{}
foreach ($kind in $expanded) {
    if ($kind -eq 'workbuddy') { continue }
    $dir = Resolve-TargetDir -Kind $kind
    if (-not $byDir.Contains($dir)) { $byDir[$dir] = [System.Collections.Generic.List[string]]::new() }
    $byDir[$dir].Add($kind)
}
foreach ($dir in $byDir.Keys) {
    $labels = @($byDir[$dir])
    Write-Host ("target: {0} -> {1}" -f ($labels -join ', '), $dir)
    if ($Uninstall) {
        Uninstall-SkillsFrom -Dir $dir -Skills $skills -TargetLabels $labels
    }
    else {
        Install-SkillsTo -Dir $dir -Skills $skills
    }
}

# --- WorkBuddy desktop zips -------------------------------------------------
if ($expanded -contains 'workbuddy') {
    Export-WorkBuddyZips -Skills $skills
}

Write-Host ''
if ($Uninstall) {
    Write-Host 'Done. Removed context-rot-kit skills from selected targets.'
}
else {
    Write-Host 'Done. Verify each host with HOSTS.md (paths and checks).'
}
if ($DryRun) { Write-Host 'Dry run only: no files were written or removed.' }
