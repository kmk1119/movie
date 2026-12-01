$ErrorActionPreference = 'Continue'
Set-Location $PSScriptRoot

function Wait-Healthy([string]$svc) {
    $id = (docker compose ps -q $svc).Trim()
    for ($i = 0; $i -lt 120; $i++) {
        $st = docker inspect -f '{{.State.Health.Status}}' $id
        if ($st -eq 'healthy') { return }
        Start-Sleep -Seconds 1
    }
    throw "$svc 가 120초 안에 healthy 가 되지 않았습니다. docker compose logs $svc 로 확인하세요."
}

# 롤링 무중단 배포. 교재 deploy.sh 와 1:1 대응:
#   upstream 에서 제외 + reload  = aws elbv2 deregister-targets
#   draining 대기                = aws elbv2 wait target-deregistered (deregistration_delay)
#   컨테이너 교체                = swap.sh (docker rm -f && docker run)
#   /health 정상 대기 후 재등록  = register-targets + wait target-in-service
$DrainSec = 5

function Set-Upstream([string[]]$servers) {
    $lines = $servers | ForEach-Object { "    server $($_):8080;" }
    $conf = "upstream movie_app {`n" + ($lines -join "`n") + "`n}`n"
    [System.IO.File]::WriteAllText((Join-Path $PSScriptRoot 'nginx\upstream.conf'), $conf)
    docker compose exec -T nginx nginx -t 2>$null | Out-Null
    docker compose exec -T nginx nginx -s reload | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "nginx reload 실패" }
}

$t0 = Get-Date
Write-Host "[롤링 배포] 시작 $($t0.ToString('HH:mm:ss'))"
foreach ($svc in @('app1', 'app2')) {
    $other = if ($svc -eq 'app1') { 'app2' } else { 'app1' }
    Write-Host "-- $svc : 트래픽에서 제외 (deregister)"
    Set-Upstream @($other)
    Write-Host "   처리 중이던 요청 대기 $DrainSec 초 (draining)"
    Start-Sleep -Seconds $DrainSec
    Write-Host "   컨테이너 교체"
    docker compose up -d --no-deps --force-recreate $svc
    if ($LASTEXITCODE -ne 0) { throw "$svc 재생성 실패 - $svc 는 트래픽에서 빠진 상태입니다" }
    Write-Host "   /health 정상 대기 (target-in-service)"
    Wait-Healthy $svc
    Set-Upstream @('app1', 'app2')
    Write-Host "   다시 등록 완료"
    Start-Sleep -Seconds 2
}
$t1 = Get-Date
Write-Host "[롤링 배포] 완료 $($t1.ToString('HH:mm:ss')) (소요 $([math]::Round(($t1 - $t0).TotalSeconds,1))초)"
