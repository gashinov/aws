# ================================
# Настройки
# ================================
$cluster = "<cluster_uuid>"   # <-- УКАЖИ UUID КЛАСТЕРА
$racPath = "rac"              # путь к rac.exe (если в PATH — оставь так)


# ================================
# Получение списка сеансов RAS
# ================================
$raw = & $racPath session list --cluster $cluster 2>$null

if (-not $raw) {
    Write-Host "Не удалось получить данные от rac. Проверь rac.exe и cluster_uuid." -ForegroundColor Red
    exit
}


# ================================
# Парсинг вывода rac session list
# ================================
$blocks = $raw -split "(?m)^session:"
$sessions = @()

foreach ($block in $blocks) {
    if ($block.Trim() -eq "") { continue }

    $obj = [ordered]@{}

    foreach ($line in $block -split "`n") {
        if ($line -match "^\s+(\S+):\s*(.*)$") {
            $key = $matches[1]
            $val = $matches[2]
            $obj[$key] = $val
        }
    }

    $sessions += [PSCustomObject]$obj
}


# ================================
# Группировка по инфобазам
# ================================
$grouped = $sessions | Group-Object infobase


# ================================
# Вывод результата
# ================================
foreach ($g in $grouped) {

    $ib = $g.Name
    $count = $g.Count
    $users = ($g.Group | Select-Object -Expand usr | Sort-Object | Get-Unique)

    Write-Host "===================================="
    Write-Host "Инфобаза: $ib"
    Write-Host "Количество сеансов: $count"
    Write-Host "Пользователи:" 

    foreach ($u in $users) {
        Write-Host " - $u"
    }
}
