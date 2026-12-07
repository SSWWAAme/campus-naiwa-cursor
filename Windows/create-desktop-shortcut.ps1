param(
    [string] $DestinationDirectory = [Environment]::GetFolderPath('DesktopDirectory'),
    [ValidateSet('Auto', 'Client', 'Static')]
    [string] $Mode = 'Auto'
)

$ErrorActionPreference = 'Stop'

try {
    $root = [IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Path)
    if (-not (Test-Path -LiteralPath $DestinationDirectory -PathType Container)) {
        throw '找不到当前用户的桌面文件夹。'
    }

    if ($Mode -eq 'Auto') {
        $windows = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
        $architecture = $env:PROCESSOR_ARCHITEW6432
        if (-not $architecture) { $architecture = $env:PROCESSOR_ARCHITECTURE }
        $Mode = 'Static'
        if ([int]$windows.CurrentBuildNumber -ge 10240 -and $architecture -eq 'AMD64') {
            $Mode = 'Client'
        }
    }

    $client = Join-Path $root 'NaiwaCampusCursorCenter.exe'
    $arguments = ''
    $icon = ""
    if ($Mode -eq 'Client') {
        $entry = 'NaiwaCampusCursorCenter.exe'
        $target = Join-Path $root $entry
        $workingDirectory = $root
        foreach ($item in @($entry, 'resources\app.asar', 'icudtl.dat', 'locales\zh-CN.pak')) {
            if (-not (Test-Path -LiteralPath (Join-Path $root $item) -PathType Leaf)) {
                throw "缺少 $item。请从完整解压后的 Windows 文件夹里运行。"
            }
        }
        $themes = Join-Path $root 'themes\naiwa-campus\theme.json'
        if (-not (Test-Path -LiteralPath $themes -PathType Leaf)) {
            throw '找不到随包的奶蛙上大学皮肤。请从完整解压后的 Windows 文件夹里运行。'
        }
        $icon = "$client,0"
        $description = '打开奶蛙上大学客户端，应用皮肤、调整大小或恢复默认。'
    } else {
        $workingDirectory = Join-Path $root 'Windows7-11-静态安装'
        if (-not (Test-Path -LiteralPath (Join-Path $workingDirectory 'install-windows-7-11.cmd') -PathType Leaf)) {
            throw '静态安装文件不齐全。请完整下载 Windows 文件夹。'
        }
        $target = Join-Path $env:WINDIR 'explorer.exe'
        $icon = "$target,0"
        $arguments = '"' + $workingDirectory + '"'
        $description = '打开奶蛙上大学静态安装目录，双击 install-windows-7-11.cmd。'
    }

    $linkPath = Join-Path $DestinationDirectory '奶蛙上大学.lnk'
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($linkPath)
    $shortcut.TargetPath = $target
    $shortcut.Arguments = $arguments
    $shortcut.WorkingDirectory = $workingDirectory
    $shortcut.Description = $description
    $shortcut.IconLocation = $icon
    $shortcut.Save()

    $saved = $shell.CreateShortcut($linkPath)
    if (-not (Test-Path -LiteralPath $linkPath -PathType Leaf) -or $saved.TargetPath -ne $target) {
        throw '快捷方式未正确保存。'
    }
    Write-Host "已创建：$linkPath"
    Write-Host '双击桌面的「奶蛙上大学」即可打开。'
} catch {
    Write-Host $_.Exception.Message
    exit 1
}
