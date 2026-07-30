# ==============================================================================
# Dynamic Portable Folder Sorter
# Clean, fast, non-admin file organization engine
# ==============================================================================

param (
    [string]$targetDir
)

# Load Windows GUI Assembly for Folder Selection Dialog
Add-Type -AssemblyName System.Windows.Forms

# 1. Resolve Target Directory
if ([string]::IsNullOrWhiteSpace($targetDir)) {
    $defaultPath = [System.IO.Path]::Combine($env:USERPROFILE, "Downloads")
    
    # GUI Dialog prompt allowing folder picking or defaulting to Downloads
    $folderBrowser = New-Object System.Windows.Forms.FolderBrowserDialog
    $folderBrowser.Description = "Select a folder to organize (Cancel defaults to Downloads):"
    $folderBrowser.SelectedPath = $defaultPath

    if ($folderBrowser.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $targetDir = $folderBrowser.SelectedPath
    } else {
        $targetDir = $defaultPath
    }
}

if (-not (Test-Path -Path $targetDir)) {
    Write-Host "[ERROR] Target directory '$targetDir' does not exist." -ForegroundColor Red
    Start-Sleep -Seconds 3
    exit
}

Write-Host "Target Directory: $targetDir" -ForegroundColor Cyan
Write-Host "Organizing files..." -ForegroundColor Yellow

# 2. Category Map Definitions
$categories = @{
    "Images"    = @(".jpg", ".jpeg", ".png", ".gif", ".bmp", ".svg", ".webp", ".tiff")
    "Documents" = @(".pdf", ".doc", ".docx", ".xls", ".xlsx", ".ppt", ".pptx", ".txt", ".csv", ".ods", ".rtf")
    "Videos"    = @(".mp4", ".mkv", ".avi", ".mov", ".wmv", ".flv", ".webm")
    "Music"     = @(".mp3", ".wav", ".flac", ".aac", ".m4a", ".ogg")
    "Archives"  = @(".zip", ".rar", ".7z", ".tar", ".gz", ".iso")
    "Programs"  = @(".exe", ".msi")
}

# 3. File Lock Verification Helper
function Test-FileLocked {
    param ([string]$Path)
    try {
        $stream = [System.IO.File]::Open($Path, 'Open', 'Write', 'None')
        if ($stream) { $stream.Close() }
        return $false
    } catch {
        return $true
    }
}

# 4. Fetch Loose Files (Ignoring script files)
$files = Get-ChildItem -Path $targetDir -File | Where-Object { 
    $_.Extension -notin @(".ps1", ".bat", ".cmd") 
}

$sortedCount = 0

foreach ($file in $files) {
    if (Test-FileLocked -Path $file.FullName) {
        Write-Warning "Skipped (File in use): $($file.Name)"
        continue
    }

    $destCategory = "Others"

    foreach ($category in $categories.Keys) {
        if ($file.Extension -in $categories[$category]) {
            $destCategory = $category
            break
        }
    }

    $destinationPath = Join-Path -Path $targetDir -ChildPath $destCategory
    if (-not (Test-Path -Path $destinationPath)) {
        New-Item -Path $destinationPath -ItemType Directory | Out-Null
    }

    Move-Item -Path $file.FullName -Destination $destinationPath -Force
    $sortedCount++
}

# 5. Purge Empty Subdirectories
Write-Host "Scanning for empty directories..." -ForegroundColor Yellow
Get-ChildItem -Path $targetDir -Recurse -Directory | Where-Object { 
    (Get-ChildItem -Path $_.FullName -Recurse -File).Count -eq 0 
} | Remove-Item -Recurse -Force

Write-Host "Done! Successfully processed $sortedCount files." -ForegroundColor Green
Start-Sleep -Seconds 2