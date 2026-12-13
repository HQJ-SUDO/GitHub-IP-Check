# GitHub 连接体检
# 作用：测出当前哪些 GitHub IP 真正可用、哪个最快，给出结论和建议
# 用法：双击同目录的「一键换GitHubIP.bat」

$ErrorActionPreference = "SilentlyContinue"

$candidates = @(
    @{ ip = "20.27.177.113"; name = "Azure 东京" },
    @{ ip = "20.233.83.145"; name = "Azure 新加坡" },
    @{ ip = "20.207.73.82";  name = "Azure 欧洲" },
    @{ ip = "20.6.7.17";     name = "Azure 东亚" },
    @{ ip = "20.217.135.5";  name = "Azure 美西" },
    @{ ip = "20.205.243.166";name = "GitHub 亚洲主站" },
    @{ ip = "20.247.166.64"; name = "Azure 备用" },
    @{ ip = "140.82.112.3";  name = "GitHub 美国 1" },
    @{ ip = "140.82.121.3";  name = "GitHub 美国 2" }
)

Write-Host ""
Write-Host "================ GitHub 连接体检 ================" -ForegroundColor Cyan
Write-Host ""

$results = @()
foreach ($c in $candidates) {
    $out = & curl.exe -s -o NUL -w "%{http_code}|%{time_total}" --resolve "github.com:443:$($c.ip)" --max-time 6 "https://github.com/" 2>$null
    $ok = $false
    $t = 0
    if ($out -match "^200\|") {
        $t = [double]($out.Split("|")[1])
        $ok = $true
        Write-Host ("  {0,-18} {1,-16} {2,6:N2}s" -f $c.ip, $c.name, $t) -ForegroundColor Green
    } else {
        Write-Host ("  {0,-18} {1,-16}   失败" -f $c.ip, $c.name) -ForegroundColor DarkGray
    }
    $results += [pscustomobject]@{ IP = $c.ip; Name = $c.name; OK = $ok; Time = $t }
}

$good = $results | Where-Object { $_.OK } | Sort-Object Time
Write-Host ""
Write-Host "=============== 结论 ===============" -ForegroundColor Cyan

if ($good.Count -eq 0) {
    Write-Host "全部 IP 都不通。" -ForegroundColor Red
    Write-Host "这说明当前时段到你这里的 GitHub 链路整体被切断，改 DNS / hosts 都没有用。" -ForegroundColor Yellow
    Write-Host "建议：换手机热点，或过一段时间再试。" -ForegroundColor Yellow
}
else {
    $best = $good[0]
    Write-Host ("可用 {0} / {1} 个，最快：{2}（{3:N2} 秒）" -f $good.Count, $candidates.Count, $best.IP, $best.Time) -ForegroundColor Green
    Write-Host ("系统 DNS 当前解析到：{0}" -f (((Resolve-DnsName github.com -Type A | Where-Object { $_.IPAddress }).IPAddress) -join ", "))
    Write-Host ""

    if ($best.Time -lt 2) {
        Write-Host "线路状态良好。如果浏览器仍打不开，那是浏览器缓存了旧的失败状态：" -ForegroundColor Green
        Write-Host "  1) 把浏览器所有窗口关掉再重新打开" -ForegroundColor White
        Write-Host "  2) 或按 Ctrl+F5 强制刷新" -ForegroundColor White
    }
    elseif ($best.Time -lt 5) {
        Write-Host "线路可用但偏慢。浏览器能打开，只是加载会卡，耐心等一下即可。" -ForegroundColor Yellow
    }
    else {
        Write-Host ("可用但很慢（{0:N1} 秒）。如果持续这样，建议换手机热点。" -f $best.Time) -ForegroundColor Yellow
    }

    Write-Host ""
    Write-Host "提示：本工具只做检测，不修改 hosts。" -ForegroundColor DarkGray
    Write-Host "      固定某个 IP 看似有用，但那个 IP 一旦失效，反而会让全站打不开。" -ForegroundColor DarkGray
}

Write-Host ""
if ($env:GITHUB_IP_NO_PAUSE -ne "1") { Read-Host "按回车退出" }
