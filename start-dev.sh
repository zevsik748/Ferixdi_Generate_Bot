#!/bin/bash

# Скрипт для локального запуска без Docker
echo "Запуск системы в режиме разработки..."

# Проверяем наличие Python
if ! command -v python3 &> /dev/null; then
    echo "Python 3 не установлен. Пожалуйста, установите Python 3.8+ и попробуйте снова."
    exit 1
fi

# Проверяем наличие Node.js
if ! command -v node &> /dev/null; then
    echo "Node.js не установлен. Пожалуйста, установите Node.js 16+ и попробуйте снова."
    exit 1
fi

# Проверяем наличие pnpm
if ! command -v pnpm &> /dev/null; then
    echo "pnpm не установлен. Установка pnpm..."
    npm install -g pnpm
fi

# Проверяем .env файл
if [ ! -f .env ]; then
    echo "Создание .env файла из шаблона..."
    cp .env.example .env
    echo "Пожалуйста, отредактируйте файл .env и установите TELEGRAM_BOT_TOKEN"
    read -p "Нажмите Enter после настройки .env файла..."
fi

# Загружаем переменные окружения
source .env

if [ -z "$TELEGRAM_BOT_TOKEN" ]; then
    echo "TELEGRAM_BOT_TOKEN не установлен. Пожалуйста, настройте .env файл."
    exit 1
fi

# Создаем виртуальное окружение Python если его нет
if [ ! -d "venv" ]; then
    echo "Создание виртуального окружения Python..."
    python3 -m venv venv
fi

# Активируем виртуальное окружение
source venv/bin/activate

# Устанавливаем зависимости Python
echo "Установка зависимостей Python..."
cd backend
pip install -r requirements.txt
cd ..

# Устанавливаем зависимости Node.js
echo "Установка зависимостей Node.js..."
cd frontend/admin-panel
pnpm install
cd ../..

# Создаем необходимые директории
mkdir -p backend/uploads

# Запускаем сервисы в фоне
echo "Запуск backend сервера..."
cd backend
uvicorn app.main:app --host 0.0.0.0 --port 8000 &
BACKEND_PID=$!
cd ..

echo "Запуск Telegram бота..."
cd bot
python bot.py &
BOT_PID=$!
cd ..

echo "Запуск frontend (React)..."
cd frontend/admin-panel
pnpm run dev &
FRONTEND_PID=$!
cd ../..

echo ""
echo "====================================================="
echo "🚀 Система запущена в режиме разработки!"
echo "====================================================="
echo "📊 API сервер: http://localhost:8000"
echo "📋 API документация: http://localhost:8000/docs"
echo "🎛️  Админ-панель: http://localhost:5173"
echo "🤖 Telegram бот: работает"
echo "====================================================="
echo ""
echo "PIDs процессов:"
echo "Backend: $BACKEND_PID"
echo "Bot: $BOT_PID"
echo "Frontend: $FRONTEND_PID"
echo ""
echo "Для остановки всех сервисов нажмите Ctrl+C"
echo ""

# Обработчик сигнала завершения
trap 'echo "\nОстановка сервисов..."; kill $BACKEND_PID $BOT_PID $FRONTEND_PID 2>/dev/null; exit 0' INT

# Ожидаем завершения
wait
