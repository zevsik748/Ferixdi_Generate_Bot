#!/bin/bash

# Скрипт для запуска системы обработки заказов
echo "Запуск системы обработки заказов на генерацию изображений..."

# Проверяем наличие Docker
if ! command -v docker &> /dev/null; then
    echo "Docker не установлен. Пожалуйста, установите Docker и попробуйте снова."
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "Docker Compose не установлен. Пожалуйста, установите Docker Compose и попробуйте снова."
    exit 1
fi

# Проверяем наличие .env файла
if [ ! -f .env ]; then
    echo "Файл .env не найден. Создание из шаблона..."
    cp .env.example .env
    echo "Пожалуйста, отредактируйте файл .env и установите TELEGRAM_BOT_TOKEN, затем запустите скрипт снова."
    exit 1
fi

# Проверяем наличие токена
if ! grep -q "TELEGRAM_BOT_TOKEN=.*[^[:space:]]" .env; then
    echo "TELEGRAM_BOT_TOKEN не установлен в файле .env."
    echo "Пожалуйста, получите токен от @BotFather и добавьте его в .env файл."
    exit 1
fi

# Создаем необходимые директории
mkdir -p backend/uploads

echo "Сборка и запуск контейнеров..."
docker-compose up -d --build

echo "Ожидание запуска сервисов..."
sleep 10

# Проверяем статус сервисов
echo "Проверка статуса сервисов:"
docker-compose ps

echo ""
echo "====================================================="
echo "🚀 Система запущена!"
echo "====================================================="
echo "📊 API сервер: http://localhost:8000"
echo "📋 API документация: http://localhost:8000/docs"
echo "🎛️  Админ-панель: http://localhost:3000"
echo "🤖 Telegram бот: готов к приему заказов"
echo "====================================================="
echo ""
echo "Для просмотра логов используйте:"
echo "  docker-compose logs -f [service_name]"
echo ""
echo "Для остановки системы:"
echo "  docker-compose down"
echo ""
