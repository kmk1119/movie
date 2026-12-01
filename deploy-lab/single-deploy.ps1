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

# 단일 배포: 떠 있던 컨테이너를 내리고(docker stop) 새로 띄운다(docker run).
# 그 사이 8081 포트를 잡고 있는 프로세스가 없으므로 요청은 Connection refused 로 실패한다.
$t0 = Get-Date
Write-Host "[단일 배포] app1 교체 시작 $($t0.ToString('HH:mm:ss'))"
docker compose up -d --no-deps --force-recreate app1
if ($LASTEXITCODE -ne 0) { throw "app1 재생성 실패" }
Wait-Healthy app1
$t1 = Get-Date
Write-Host "[단일 배포] 완료 $($t1.ToString('HH:mm:ss')) (소요 $([math]::Round(($t1 - $t0).TotalSeconds,1))초)"
