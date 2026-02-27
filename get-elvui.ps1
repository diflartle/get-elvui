function Get-ElvUI {
    # This may break if they change how they name the files.
    $wowdirectory = 'C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns'
    $tocfile = Get-Content (Join-Path -path $wowdirectory -ChildPath 'Elvui\ElvUI_mainline.toc')
    if (get-variable matches -ErrorAction SilentlyContinue) {
        Remove-Variable matches
    }
    foreach ($line in $tocfile) {
        $null = $line -match '^## Version: v(?<ver>.+)$'
        if ($matches) {
            break
        }
    }
    $installedversion = $matches['ver']
    $x = Invoke-RestMethod -Uri 'https://api.tukui.org/v1/addon/elvui'
    if ($installedversion -ne $x.version) {
        # download the file
        Invoke-WebRequest -Uri $x.url -OutFile "$home\downloads\elvui-$($x.version).zip"
        # remove existing addon folders before extracting
        $zip = [System.IO.Compression.ZipFile]::OpenRead("$home\downloads\elvui-$($x.version).zip")
        $folders = $zip.Entries.FullName | ForEach-Object { ($_ -split '/')[0] } | Select-Object -Unique
        $zip.Dispose()
        foreach ($folder in $folders) {
            $folderPath = Join-Path -Path $wowdirectory -ChildPath $folder
            if (Test-Path $folderPath) {
                Remove-Item -Path $folderPath -Recurse -Force
            }
        }
        # extract it to the default addons folder, -force overwrites.
        Expand-Archive -Path "$home\downloads\elvui-$($x.version).zip" -DestinationPath $wowdirectory -Force
        # delete the downloaded zip
        Remove-Item -Path "$home\downloads\elvui-$($x.version).zip"
        $null = (Invoke-RestMethod -Uri $x.changelog_url) -match '### Version([\s\S]*?)(?=### Version)'
        $matches[0].trim()    
    }
    else {
        return @"
InstalledVersion: $InstalledVersion
LatestVersion: $($x.version)
"@
    }
}
