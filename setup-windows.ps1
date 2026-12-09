param([string]$Archive, [switch]$QuickOnly, [switch]$DownloadOnly)
$ErrorActionPreference = 'Stop'
function Hash-Archive([string]$File) {
    $s = [IO.File]::OpenRead($File)
    $alg = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($alg.ComputeHash($s)).Replace('-','').ToLowerInvariant() } finally { $s.Dispose(); $alg.Dispose() }
}
$name = 'campus-naiwa-cursor-Windows.zip'
    $expected = 'e65fa2b2db052338cbd7476d88039aa1044d12c3b82a42e08535c6be87cbeab0'
    $parts = @(
        ,@('campus-naiwa-cursor-Windows.zip.001','d26ac016f16fa1dc9612353ec23838775bc7e0cda58cefe1074588c57ddc3586')
        ,@('campus-naiwa-cursor-Windows.zip.002','ac43fb34a430bf3b148a01cd2c7dbfbd22840c694b995af750eb94597bb056a0')
        ,@('campus-naiwa-cursor-Windows.zip.003','8593f987bb2c4d323bcfdfe767e6bfd419dd738a9339085a908e0d4b58006d24')
        ,@('campus-naiwa-cursor-Windows.zip.004','f4f42af4f86d107b54109abd0e794288c707e708e4934b55d9bdb555aa1ad056')
        ,@('campus-naiwa-cursor-Windows.zip.005','a8ed1f4316b1575e039bd0abe6bb99e96090abaebabfbc223471e7bd560d50df')
        ,@('campus-naiwa-cursor-Windows.zip.006','fc12fb3e7cc78639b4f618560489c465c7e1f725319a91ca0962df1295182918')
        ,@('campus-naiwa-cursor-Windows.zip.007','b02a6120d67ffa2b5a89e0839983464edd7a3ca851f249d3bacc0b22e897b474')
        ,@('campus-naiwa-cursor-Windows.zip.008','a3bcb2edcbcadb016c6da3247ef4cdf507665e81459a3892468530628c36ef86')
        ,@('campus-naiwa-cursor-Windows.zip.009','64e4a98a3408589458d227c987d0938ee0ee86b7a4914faf9d376e7189217dd1')
        ,@('campus-naiwa-cursor-Windows.zip.010','e5a5565daec6b9b397febab50d28bfbf3693e691ce159521cac94a55b996107f')
        ,@('campus-naiwa-cursor-Windows.zip.011','44452abe5dfb18325fdab027e6606b2fb8afaccf52caa87fb7205f064ac8a01d')
        ,@('campus-naiwa-cursor-Windows.zip.012','7007ff1e59ddb41a3051db0286afa74124e1c418138db45e4b3398544c3e9552')
        ,@('campus-naiwa-cursor-Windows.zip.013','64f0ad6b094db97a7d343b62a788a676a489b97a7efc8b83998b9084f66c69c5')
        ,@('campus-naiwa-cursor-Windows.zip.014','2157a423f6b8655fb7c8b1025f98fa55d9c08700d36e7804ab2f1094c74c1c6f')
        ,@('campus-naiwa-cursor-Windows.zip.015','60bae441ceb8a1df2259f82e84378e5b309aa7cae1adb8a14f9b5861b93b9e87')
    )
if ($QuickOnly) { throw '此主题的快速安装 ZIP 包含在 Windows 文件夹中' }
$cache = Join-Path $env:LOCALAPPDATA 'CursorThemes\Downloads\campus-naiwa-cursor\v1.1.0'
[void][IO.Directory]::CreateDirectory($cache)
if (!$Archive) {
    $Archive = Join-Path $cache $name
    if (!(Test-Path -LiteralPath $Archive) -or (Hash-Archive $Archive) -ne $expected) {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072
        $pieces = @()
        foreach ($part in $parts) {
            $file = Join-Path $cache $part[0]
            if (!(Test-Path -LiteralPath $file) -or (Hash-Archive $file) -ne $part[1]) {
                $download = $file + '.' + [guid]::NewGuid().ToString('N')
                for ($attempt=0; $attempt -lt 4; $attempt++) {
                    try {
                        (New-Object Net.WebClient).DownloadFile(('https://github.com/SSWWAAme/campus-naiwa-cursor/releases/download/v1.1.0/' + $part[0]), $download)
                        if ((Hash-Archive $download) -ne $part[1]) { throw '分段下载校验失败' }
                        Move-Item -LiteralPath $download -Destination $file -Force
                        break
                    } catch { if ($attempt -eq 3) { throw }; Start-Sleep -Seconds 2 }
                }
            }
            $pieces += $file
        }
        $joined = $Archive + '.' + [guid]::NewGuid().ToString('N')
        $target = [IO.File]::Open($joined,'CreateNew','Write','None')
        try {
            $buf=New-Object byte[] 1048576
            foreach ($file in $pieces) {
                $s=[IO.File]::OpenRead($file)
                try { while (($n=$s.Read($buf,0,$buf.Length)) -gt 0) { $target.Write($buf,0,$n) } } finally { $s.Dispose() }
            }
        } finally { $target.Dispose() }
        if ((Hash-Archive $joined) -ne $expected) { throw '合并后的 ZIP 未通过完整性检查' }
        Move-Item -LiteralPath $joined -Destination $Archive -Force
        foreach ($file in $pieces) { Remove-Item -LiteralPath $file -Force }
    }
}
if ((Hash-Archive $Archive) -ne $expected) { throw '完整包 SHA-256 校验失败' }
if ($QuickOnly -or $DownloadOnly) { Write-Output $Archive; return }
$tmp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($tmp)
try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($Archive,$tmp)
    & (Join-Path $tmp 'Windows（需要全部下载本文件夹）\install-windows.ps1')
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force
}
