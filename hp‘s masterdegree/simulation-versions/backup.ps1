[CmdletBinding()]
param(
    [switch]$Once,
    [switch]$RequestMajor,
    [switch]$LocalOnly
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$cfg = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'config.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$history = Join-Path $PSScriptRoot 'versions'
$staging = Join-Path $PSScriptRoot 'upload-staging'
$majorFile = Join-Path $PSScriptRoot 'next-major'
$log = Join-Path $PSScriptRoot 'backup.log'
if ($RequestMajor) {
    if (Test-Path -LiteralPath $majorFile) { throw 'A major version request is already pending.' }
    $request = [IO.File]::Open($majorFile, [IO.FileMode]::CreateNew)
    try {
        $id = [Text.Encoding]::ASCII.GetBytes([guid]::NewGuid().ToString())
        $request.Write($id, 0, $id.Length)
    } finally { $request.Dispose() }
    Write-Output 'Major version requested.'
    return
}
$utf8 = New-Object System.Text.UTF8Encoding($false)
$source = (Get-Item -LiteralPath $cfg.source).FullName.TrimEnd('\')
$env:GH_PROMPT_DISABLED = '1'
$env:GH_NO_UPDATE_NOTIFIER = '1'
$gh = Join-Path $PSScriptRoot 'gh.exe'
New-Item -ItemType Directory -Path $history,$staging -Force | Out-Null

function Write-BackupLog([string]$message) {
    [IO.File]::AppendAllText($log, ('{0:yyyy-MM-dd HH:mm:ss zzz} {1}{2}' -f [DateTimeOffset]::Now,$message,[Environment]::NewLine), $utf8)
}

function Read-Inventory {
    $dirs = New-Object 'System.Collections.Generic.Stack[string]'
    $dirs.Push($source)
    $rows = while ($dirs.Count) {
        foreach ($item in (Get-ChildItem -LiteralPath ($dirs.Pop()) -Force)) {
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
            if ($item.PSIsContainer) {
                if ($item.Name -notin @('.git','.agents','.codex','slprj','sccprj','codegen')) { $dirs.Push($item.FullName) }
                continue
            }
            if ($item.Name -match '^(~\$|\.env(?:\.|$))|(?:\.(?:slxc|tmp|swp|asv|autosave|pem|pfx|key)|\.DS_Store)$') { continue }
            $relative = $item.FullName.Substring($source.Length + 1).Replace('\','/')
            [pscustomobject]@{ Path=$item.FullName; Name=$relative; Size=$item.Length; Ticks=$item.LastWriteTimeUtc.Ticks }
        }
    }
    @($rows | Sort-Object -Property Name)
}

function Get-InventoryId($items) {
    $rows = @($items | Select-Object Name,Size,Ticks)
    $bytes = $utf8.GetBytes((ConvertTo-Json -InputObject $rows -Compress))
    $hasher = [Security.Cryptography.SHA256]::Create()
    try { [BitConverter]::ToString($hasher.ComputeHash($bytes)).Replace('-','').ToLowerInvariant() }
    finally { $hasher.Dispose() }
}

function Read-Versions {
    @(Get-ChildItem -LiteralPath $history -Filter 'simulation-v*.zip' -File |
        Where-Object Name -Match '^simulation-v\d+\.\d+\.zip$' |
        Sort-Object { [version]($_.BaseName.Substring(12)) })
}

function Read-Manifest([string]$path) {
    $zip = [IO.Compression.ZipFile]::OpenRead($path)
    try {
        $reader = New-Object IO.StreamReader($zip.GetEntry('backup-manifest.json').Open(),$utf8)
        try { $reader.ReadToEnd() | ConvertFrom-Json } finally { $reader.Dispose() }
    } finally { $zip.Dispose() }
}

function New-Snapshot($items,[string]$fingerprint,[string]$version,[string]$requestId) {
    if (!$items.Count) { throw 'Source is empty; backup was skipped.' }
    $dest = Join-Path $history "simulation-v$version.zip"
    $temporary = "$dest.partial"
    if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary }
    try {
        $zip = [IO.Compression.ZipFile]::Open($temporary,[IO.Compression.ZipArchiveMode]::Create)
        try {
            foreach ($file in $items) {
                [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,$file.Path,$file.Name) | Out-Null
            }
            $writer = New-Object IO.StreamWriter($zip.CreateEntry('backup-manifest.json').Open(),$utf8)
            try {
                $writer.Write((@{version=$version; fingerprint=$fingerprint; request=$requestId; createdUtc=[DateTime]::UtcNow.ToString('o'); files=$items.Count} | ConvertTo-Json))
            } finally { $writer.Dispose() }
        } finally { $zip.Dispose() }
        if ((Get-InventoryId @(Read-Inventory)) -ne $fingerprint) { throw 'Source changed during packaging; the next scan will retry.' }
        [IO.File]::Move($temporary,$dest)
        Write-BackupLog "Local snapshot $version ($($items.Count) source files)"
    } finally {
        if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary }
    }
}

function New-UploadArchive([IO.FileInfo]$snapshot) {
    $dest = Join-Path $staging $snapshot.Name
    if (Test-Path -LiteralPath $dest) { return $dest }
    $tmp = "$dest.partial"
    if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp }
    try {
        $inputZip = [IO.Compression.ZipFile]::OpenRead($snapshot.FullName)
        try {
            $output = [IO.Compression.ZipFile]::Open($tmp,[IO.Compression.ZipArchiveMode]::Create)
            try {
                foreach ($entry in $inputZip.Entries) {
                    if ($entry.FullName -match '(^|/)永磁涡流阻尼与拦阻文献/[^/]+\.pdf$' -and
                        $entry.Name -notlike '02_Kou等_2019_*') { continue }
                    $copy = $output.CreateEntry($entry.FullName)
                    $copy.LastWriteTime = $entry.LastWriteTime
                    $src = $entry.Open()
                    try {
                        $dst = $copy.Open()
                        try { $src.CopyTo($dst) } finally { $dst.Dispose() }
                    } finally { $src.Dispose() }
                }
            } finally { $output.Dispose() }
        } finally { $inputZip.Dispose() }
        [IO.File]::Move($tmp,$dest)
        $dest
    } finally {
        if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp }
    }
}

function Invoke-GitHub {
    $result = & $gh @args
    if ($LASTEXITCODE -ne 0) { throw "GitHub CLI failed with exit code $LASTEXITCODE at $($args[0])." }
    $result
}

function Sync-RecentVersions {
    $repo = Invoke-GitHub api "repos/$($cfg.repository)" | ConvertFrom-Json
    if (!$repo.private -or $repo.full_name -ine $cfg.repository) { throw 'Configured GitHub repository did not pass the private repository check.' }
    $url = "repos/$($cfg.repository)/releases/tags/$($cfg.tag)"
    $release = Invoke-GitHub api $url | ConvertFrom-Json
    $desired = @(Read-Versions | Select-Object -Last 2)
    foreach ($local in $desired) {
        $pkg = Get-Item -LiteralPath (New-UploadArchive $local)
        $digest = 'sha256:' + (Get-FileHash -LiteralPath $pkg.FullName).Hash.ToLowerInvariant()
        $existing = @($release.assets | Where-Object { $_.name -eq $local.Name })
        if (!$existing.Count) {
            if ($pkg.Length -ge 2GB) { throw "$($pkg.Name) exceeds the GitHub Releases file limit." }
            Invoke-GitHub release upload $cfg.tag $pkg.FullName --repo $cfg.repository | Out-Null
            $release = Invoke-GitHub api $url | ConvertFrom-Json
            $existing = @($release.assets | Where-Object { $_.name -eq $local.Name })
        }
        if ($existing.Count -ne 1 -or $existing[0].digest -ne $digest -or
            $existing[0].size -ne $pkg.Length -or $existing[0].state -ne 'uploaded') {
            throw "GitHub could not verify $($local.Name); older cloud versions were retained."
        }
        Write-BackupLog "GitHub verified $($local.Name) $digest"
    }
    $keep = @($desired | ForEach-Object Name)
    $old = @($release.assets | Where-Object { $_.name -match '^simulation-v\d+\.\d+\.zip$' -and $_.name -notin $keep })
    foreach ($asset in $old) {
        Invoke-GitHub api --method DELETE "repos/$($cfg.repository)/releases/assets/$($asset.id)" | Out-Null
        Write-BackupLog "GitHub retired $($asset.name)"
    }
    $check = Invoke-GitHub api $url | ConvertFrom-Json
    $names = @($check.assets | Where-Object name -Match '^simulation-v\d+\.\d+\.zip$' | ForEach-Object name)
    if (($names.Count -ne $keep.Count) -or @($keep | Where-Object { $_ -notin $names }).Count) {
        throw 'Cloud retention could not be verified.'
    }
    foreach ($pkg in (Get-ChildItem -LiteralPath $staging -Filter 'simulation-v*.zip' -File)) {
        if ($pkg.Name -notin $keep) { Remove-Item -LiteralPath $pkg.FullName }
    }
    Write-BackupLog "GitHub retained $($keep -join ', ')"
}

$lock = [IO.File]::Open((Join-Path $PSScriptRoot 'watcher.lock'),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
try {
    $lastFile = Read-Versions | Select-Object -Last 1
    $last = if ($lastFile) { Read-Manifest $lastFile.FullName } else { $null }
    $previousScan = $null
    $needsSync = !$LocalOnly -and [bool]$last
    Write-BackupLog "Watcher started, source $source"
    do {
        try {
            $items = @(Read-Inventory)
            $scan = Get-InventoryId $items
            $requested = if (Test-Path -LiteralPath $majorFile) { [IO.File]::ReadAllText($majorFile).Trim() } else { '' }
            if ($requested -and $last -and $requested -eq $last.request) {
                Remove-Item -LiteralPath $majorFile
                $requested = ''
            }
            if ($scan -eq $previousScan -and (!$last -or $last.fingerprint -ne $scan -or $requested)) {
                if (!$last) { $version = '1.0' }
                else {
                    $number = [version]$last.version
                    $version = if ($requested) { "$($number.Major + 1).0" } else { "$($number.Major).$($number.Minor + 1)" }
                }
                New-Snapshot $items $scan $version $requested
                $last = Read-Manifest (Join-Path $history "simulation-v$version.zip")
                if ($requested) { Remove-Item -LiteralPath $majorFile }
                $needsSync = !$LocalOnly
            }
            if ($needsSync) { Sync-RecentVersions; $needsSync = $false }
            if ($Once -and $scan -eq $previousScan) { break }
            $previousScan = $scan
            Start-Sleep -Seconds ([int]$cfg.scanSeconds)
        } catch {
            Write-BackupLog "ERROR: $($_.Exception.Message)"
            if ($Once) { throw }
            Start-Sleep -Seconds 30
        }
    } while ($true)
} finally { $lock.Dispose() }

