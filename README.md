# Система обработки заказов на генерацию изображений

Полнофункциональная система для обработки заказов на генерацию изображений через Telegram бота с веб-интерфейсом для администратора.

## Особенности

- **Telegram бот для клиентов**: Принимает текстовые запросы и генерирует уникальные номера заказов
- **Автоматические уведомления**: Пересылает все новые заказы администратору
- **Админ-панель**: Современный веб-интерфейс с темной темой и синими акцентами
- **Автоматическая доставка**: Отправляет готовые результаты клиентам через Telegram
- **Полная трассировка**: Отслеживание всех заказов от создания до выполнения

## Архитектура

```
Клиенты (Telegram) → Telegram Бот → FastAPI Backend → SQLite БД
                                    ↓
Администратор (Telegram) ← React Админ-панель
```

### Компоненты:

1. **Backend** (`backend/`): FastAPI сервер с SQLite базой данных
2. **Bot** (`bot/`): Telegram бот на python-telegram-bot
3. **Frontend** (`frontend/admin-panel/`): React приложение с TypeScript и Tailwind CSS

## Быстрый старт (через Docker)

### Предварительные требования:
- Docker и Docker Compose
- Telegram Bot Token (см. раздел "Настройка Telegram бота")

### Инструкции:

1. **Клонируем проект:**
```bash
git clone <repository-url>
cd image-order-system
```

2. **Настраиваем переменные окружения:**
```bash
cp .env.example .env
# Отредактируйте .env файл и вставьте ваш TELEGRAM_BOT_TOKEN
```

3. **Запускаем систему:**
```bash
docker-compose up -d
```

4. **Проверяем работу:**
- API: http://localhost:8000
- Админ-панель: http://localhost:3000
- Telegram бот: отправьте `/start` вашему боту

## Настройка Telegram бота

### 1. Создание бота через BotFather:

1. Откройте Telegram и найдите `@BotFather`
2. Отправьте `/newbot`
3. Введите имя бота (например: "Генератор изображений")
4. Введите username бота (например: `image_generator_bot`)
5. Скопируйте полученный токен

### 2. Настройка команд бота:
Отправьте BotFather команду `/setcommands` и вставьте:
```
start - Начать работу с ботом
```

### 3. Настройка переменных окружения:
В файле `.env` установите:
```env
TELEGRAM_BOT_TOKEN=YOUR_BOT_TOKEN_HERE
```

## Развертывание на продакшене

### VPS/дедикатед сервер:

1. **Подготовка сервера:**
```bash
# Обновляем систему
sudo apt update && sudo apt upgrade -y

# Устанавливаем Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Устанавливаем Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/download/v2.21.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
```

2. **Копирование проекта:**
```bash
scp -r ./image-order-system user@your-server:/home/user/
```

3. **Настройка для продакшена:**
```bash
# На сервере
cd /home/user/image-order-system
cp .env.example .env
# Отредактируйте .env с продакшен настройками:
echo "TELEGRAM_BOT_TOKEN=YOUR_TOKEN" > .env
echo "API_BASE_URL=http://your-domain.com:8000" >> .env
```

4. **Запуск:**
```bash
docker-compose up -d
```

5. **Настройка обратного прокси (Nginx):**
```nginx
# /etc/nginx/sites-available/image-orders
server {
    listen 80;
    server_name your-domain.com;

    # API
    location /api/ {
        proxy_pass http://localhost:8000/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    # Админ-панель
    location / {
        proxy_pass http://localhost:3000/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

## Разработка и отладка

### Локальная разработка:

1. **Backend:**
```bash
cd backend
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

2. **Telegram Bot:**
```bash
cd bot
TELEGRAM_BOT_TOKEN=your_token python bot.py
```

3. **Frontend:**
```bash
cd frontend/admin-panel
pnpm install
pnpm run dev
```

### Полезные команды:

```bash
# Просмотр логов
docker-compose logs -f bot
docker-compose logs -f backend

# Перезапуск сервисов
docker-compose restart bot
docker-compose restart backend

# Остановка системы
docker-compose down

# Очистка и пересобранное развертывание
docker-compose down
docker-compose build --no-cache
docker-compose up -d
```

## API документация

После запуска backend, интерактивная API документация доступна по адресу:
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

### Основные эндпоинты:

```
POST /orders/                     # Создание заказа
GET  /orders/                     # Получение списка заказов
GET  /orders/{order_id}           # Получение заказа по ID
GET  /orders/by-number/{number}   # Получение заказа по номеру
PUT  /orders/{number}/status      # Обновление статуса заказа
POST /upload-result/{number}      # Загрузка результата
GET  /stats                       # Статистика
```

## Мониторинг и обслуживание

### Мониторинг состояния:
```bash
# Проверка статуса контейнеров
docker-compose ps

# Мониторинг ресурсов
docker stats

# Проверка базы данных
sudo du -h backend/app/orders.db
```

### Резервное копирование:
```bash
# Резервная копия базы данных
cp backend/app/orders.db backup/orders_$(date +%Y%m%d_%H%M%S).db

# Резервная копия файлов загрузок
tar -czf backup/uploads_$(date +%Y%m%d_%H%M%S).tar.gz backend/uploads/
```

### Очистка дискового пространства:
```bash
# Очистка Docker образов и контейнеров
docker system prune -a

# Удаление старых файлов загрузок (старше 30 дней)
find backend/uploads/ -type f -mtime +30 -delete
```

## Отладка проблем

### Частые проблемы:

1. **Бот не отвечает:**
   - Проверьте правильность TELEGRAM_BOT_TOKEN
   - Проверьте логи: `docker-compose logs bot`

2. **Ошибка подключения к API:**
   - Убедитесь, что backend запущен: `docker-compose ps`
   - Проверьте API_BASE_URL в конфигурации

3. **Проблемы с загрузкой файлов:**
   - Проверьте права доступа к директории uploads/
   - Проверьте доступное дисковое пространство

4. **Не работает админ-панель:**
   - Проверьте консоль браузера на наличие ошибок
   - Убедитесь, что API_BASE_URL правильно настроен

### Логи:
```bash
# Полные логи всех сервисов
docker-compose logs

# Логи конкретного сервиса в реальном времени
docker-compose logs -f bot
docker-compose logs -f backend
```

## Безопасность

### Рекомендации для продакшена:

1. **Ограничение доступа к API:**
   - Настройте firewall для ограничения доступа
   - Используйте обратный прокси с SSL

2. **Защита бота:**
   - Не публикуйте токен бота
   - Используйте webhook вместо polling для продакшена

3. **Ограничение размера файлов:**
   - Настройте максимальные размеры для загрузки

## Лицензия

MIT License - см. файл LICENSE для подробностей.

## Поддержка

Для вопросов и поддержки обращайтесь к администратору @fexixx6.
