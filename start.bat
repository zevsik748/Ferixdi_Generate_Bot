@echo off
echo Запуск системы обработки заказов на генерацию изображений...

REM Проверяем наличие Docker
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo Docker не установлен. Пожалуйста, установите Docker Desktop и попробуйте снова.
    pause
    exit /b 1
)

docker-compose --version >nul 2>&1
if %errorlevel% neq 0 (
    echo Docker Compose не установлен. Пожалуйста, установите Docker Compose и попробуйте снова.
    pause
    exit /b 1
)

REM Проверяем наличие .env файла
if not exist .env (
    echo Файл .env не найден. Создание из шаблона...
    copy .env.example .env
    echo Пожалуйста, отредактируйте файл .env и установите TELEGRAM_BOT_TOKEN, затем запустите скрипт снова.
    pause
    exit /b 1
)

REM Создаем необходимые директории
if not exist "backend\uploads" mkdir "backend\uploads"

echo Сборка и запуск контейнеров...
docker-compose up -d --build

echo Ожидание запуска сервисов...
timeout /t 10 /nobreak >nul

REM Проверяем статус сервисов
echo Проверка статуса сервисов:
docker-compose ps

echo.
echo =====================================================
echo 🚀 Система запущена!
echo =====================================================
echo 📊 API сервер: http://localhost:8000
echo 📋 API документация: http://localhost:8000/docs
echo 🎛️  Админ-панель: http://localhost:3000
echo 🤖 Telegram бот: готов к приему заказов
echo =====================================================
echo.
echo Для просмотра логов используйте:
echo   docker-compose logs -f [service_name]
echo.
echo Для остановки системы:
echo   docker-compose down
echo.
pause
