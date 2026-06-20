#!/bin/bash
# ============================================
# Скрипт безопасной очистки системы
# Версия: 1.0
# ============================================

set -e  # Остановка при ошибке

echo "======================================"
echo "  НАЧАЛО ОЧИСТКИ СИСТЕМЫ"
echo "  Время: $(date)"
echo "======================================"

# 1. Текущее состояние
echo ""
echo "[1/8] Текущее использование диска:"
df -h / | awk 'NR==2 {print "  Used: " $3 " / " $2 " (" $5 ")"}'

# 2. Очистка кеша APT
echo ""
echo "[2/8] Очистка кеша APT..."
sudo apt-get clean -y
sudo apt-get autoclean -y
echo "  ✅ Кеш APT очищен"

# 3. Удаление неиспользуемых пакетов
echo ""
echo "[3/8] Удаление неиспользуемых пакетов..."
sudo apt-get autoremove -y
echo "  ✅ Неиспользуемые пакеты удалены"

# 4. Очистка системного журнала (journal)
echo ""
echo "[4/8] Очистка системных журналов..."
sudo journalctl --vacuum-size=200M
sudo journalctl --vacuum-time=7d
echo "  ✅ Журналы обрезаны до 200 МБ или 7 дней"

# 5. Очистка временных файлов (/tmp)
echo ""
echo "[5/8] Очистка /tmp (файлы старше 7 дней)..."
sudo find /tmp -type f -atime +7 -delete 2>/dev/null
sudo find /tmp -type d -empty -delete 2>/dev/null
echo "  ✅ Временные файлы старше 7 дней удалены"

# 6. Очистка /var/tmp
echo ""
echo "[6/8] Очистка /var/tmp (файлы старше 7 дней)..."
sudo find /var/tmp -type f -atime +7 -delete 2>/dev/null
sudo find /var/tmp -type d -empty -delete 2>/dev/null
echo "  ✅ Файлы в /var/tmp старше 7 дней удалены"

# 7. Очистка старых логов в /var/log
echo ""
echo "[7/8] Очистка старых логов (/var/log)..."
sudo find /var/log -name "*.gz" -delete 2>/dev/null
sudo find /var/log -name "*.old" -delete 2>/dev/null
sudo find /var/log -name "*.1" -delete 2>/dev/null
echo "  ✅ Старые логи удалены"

# 8. Очистка Docker/containerd (если установлены)
echo ""
echo "[8/8] Очистка контейнеров (Docker/containerd)..."

# Проверяем Docker
if command -v docker &> /dev/null; then
    echo "  🐳 Очистка Docker..."
    docker system prune -a -f --volumes 2>/dev/null || echo "  ⚠️ Docker не запущен"
fi

# Проверяем containerd
if command -v ctr &> /dev/null; then
    echo "  📦 Очистка containerd..."
    sudo ctr image prune 2>/dev/null || echo "  ⚠️ containerd не активен"
fi

# Проверяем crictl (Kubernetes)
if command -v crictl &> /dev/null; then
    echo "  ☸️ Очистка crictl..."
    sudo crictl rmi --prune 2>/dev/null || echo "  ⚠️ crictl не активен"
fi

echo "  ✅ Контейнеры очищены"

# 9. Итоговый результат
echo ""
echo "======================================"
echo "  РЕЗУЛЬТАТ"
echo "======================================"
df -h / | awk 'NR==2 {print "  Used: " $3 " / " $2 " (" $5 ")"}'
echo ""
echo "  ✅ Очистка завершена успешно!"
echo "  Время завершения: $(date)"
echo "======================================"

# 10. Предупреждение о SWAP
echo ""
echo "⚠️  Если диск всё ещё забит:"
echo "   - Проверьте размер /swap.img (sudo du -sh /swap.img)"
echo "   - Уменьшите swap: sudo swapoff /swap.img && sudo rm /swap.img && sudo fallocate -l 2G /swap.img && sudo mkswap /swap.img && sudo swapon /swap.img"
echo "   - Проверьте /var/lib (sudo du -sh /var/lib/* | sort -rh | head -10)"
echo ""
