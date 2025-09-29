# Структура проекта

```
image-order-system/
│
├── .env.example                 # Пример конфигурации
├── .env                         # Конфигурация (создать самостоятельно)
├── docker-compose.yml           # Docker Compose конфигурация
├── README.md                    # Полная документация
├── start.sh                     # Скрипт запуска (Linux/macOS)
├── start.bat                    # Скрипт запуска (Windows)
├── start-dev.sh                 # Скрипт для разработки
│
├── backend/                     # FastAPI сервер
│   ├── Dockerfile
│   ├── requirements.txt
│   ├── uploads/                 # Директория для загрузок (автосоздается)
│   └── app/
│       ├── __init__.py
│       ├── main.py              # Основное FastAPI приложение
│       ├── database.py          # Модели базы данных
│       ├── schemas.py           # Pydantic схемы
│       ├── crud.py              # CRUD операции
│       └── orders.db            # SQLite база данных (автосоздается)
│
├── bot/                         # Telegram бот
│   ├── Dockerfile
│   ├── config.py                # Конфигурация бота
│   └── bot.py                   # Основной код бота
│
└── frontend/                    # React админ-панель
    └── admin-panel/
        ├── Dockerfile
        ├── nginx.conf
        ├── package.json
        ├── pnpm-lock.yaml
        ├── tsconfig.json
        ├── tailwind.config.js
        ├── vite.config.ts
        ├── dist/                    # Собранное приложение
        ├── public/
        └── src/
            ├── App.tsx              # Основной компонент админ-панели
            └── main.tsx
```

## Описание компонентов

### Backend (FastAPI)
- **main.py**: Основное приложение с API эндпоинтами
- **database.py**: SQLAlchemy модели и подключение к базе данных
- **schemas.py**: Pydantic схемы для валидации данных
- **crud.py**: CRUD операции с базой данных

### Bot (Telegram)
- **config.py**: Конфигурация бота, сообщения и настройки
- **bot.py**: Основная логика бота, обработка сообщений

### Frontend (React + TypeScript)
- **App.tsx**: Основной компонент с полной функциональностью админ-панели
- Поддерживает фильтрацию, статистику, загрузку файлов
- Темная тема с синими акцентами

### Конфигурационные файлы
- **.env.example**: Пример конфигурации переменных окружения
- **docker-compose.yml**: Оркестрация всех сервисов
- **start.sh/start.bat**: Скрипты автоматического запуска
