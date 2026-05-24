$files = Get-ChildItem -Path .git/lost-found/other/ -ErrorAction SilentlyContinue

foreach ($file in $files) {
    $content = Get-Content -Path $file.FullName -Raw -ErrorAction SilentlyContinue
    if ($content -match "youtube.png") {
        Write-Output "FOUND youtube.png in file: $($file.Name)"
    }
}
