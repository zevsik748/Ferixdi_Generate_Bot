#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Тестовый скрипт для проверки функциональности загрузки файлов
"""

import requests
import os
import json
from PIL import Image
import io

# Базовый URL API
API_BASE_URL = "http://localhost:8000"

def create_test_image():
    """Создает тестовое изображение"""
    # Создаем простое изображение 100x100 пикселей
    image = Image.new('RGB', (100, 100), color='red')
    
    # Сохраняем в буфер
    buffer = io.BytesIO()
    image.save(buffer, format='JPEG')
    buffer.seek(0)
    
    return buffer

def create_test_order():
    """Создает тестовый заказ"""
    order_data = {
        "client_id": "12345",
        "client_username": "test_user",
        "request_text": "Тестовый запрос на генерацию изображения"
    }
    
    response = requests.post(f"{API_BASE_URL}/orders/", json=order_data)
    
    if response.status_code == 200:
        order = response.json()
        print(f"✅ Заказ создан: {order['order_number']}")
        return order
    else:
        print(f"❌ Ошибка создания заказа: {response.text}")
        return None

def upload_result(order_number, file_buffer):
    """Загружает результат для заказа"""
    files = {
        'file': ('test_result.jpg', file_buffer, 'image/jpeg')
    }
    
    response = requests.post(
        f"{API_BASE_URL}/upload-result/{order_number}",
        files=files
    )
    
    if response.status_code == 200:
        result = response.json()
        print(f"✅ Файл загружен: {result['filename']}")
        print(f"📁 Файл доступен по адресу: {result.get('file_url', 'N/A')}")
        return result
    else:
        print(f"❌ Ошибка загрузки файла: {response.text}")
        return None

def get_order_info(order_number):
    """Получает информацию о заказе"""
    response = requests.get(f"{API_BASE_URL}/orders/by-number/{order_number}")
    
    if response.status_code == 200:
        order = response.json()
        print(f"📋 Информация о заказе {order_number}:")
        print(f"   Статус: {order['status']}")
        print(f"   Клиент: {order['client_username']} (ID: {order['client_id']})")
        print(f"   Запрос: {order['request_text']}")
        print(f"   Файл результата: {order.get('result_file_path', 'Не загружен')}")
        return order
    else:
        print(f"❌ Ошибка получения заказа: {response.text}")
        return None

def test_full_workflow():
    """Тестирует полный workflow загрузки файла"""
    print("🧪 Начинаем тестирование системы загрузки файлов...\n")
    
    # 1. Создаем тестовый заказ
    print("1️⃣ Создание тестового заказа...")
    order = create_test_order()
    if not order:
        return
    
    order_number = order['order_number']
    print(f"   Номер заказа: {order_number}\n")
    
    # 2. Проверяем статус заказа (должен быть "новый")
    print("2️⃣ Проверка начального статуса заказа...")
    get_order_info(order_number)
    print()
    
    # 3. Создаем и загружаем тестовый файл
    print("3️⃣ Создание и загрузка тестового изображения...")
    test_image = create_test_image()
    upload_result = upload_result(order_number, test_image)
    if not upload_result:
        return
    print()
    
    # 4. Проверяем обновленный статус заказа
    print("4️⃣ Проверка обновленного статуса заказа...")
    updated_order = get_order_info(order_number)
    print()
    
    # 5. Проверяем доступность файла
    print("5️⃣ Проверка доступности загруженного файла...")
    if updated_order and updated_order.get('result_file_path'):
        file_url = f"{API_BASE_URL}/uploads/{updated_order['result_file_path']}"
        response = requests.get(file_url)
        if response.status_code == 200:
            print(f"✅ Файл доступен по ссылке: {file_url}")
            print(f"   Размер файла: {len(response.content)} байт")
        else:
            print(f"❌ Файл недоступен: {response.status_code}")
    else:
        print("❌ Путь к файлу не найден в данных заказа")
    
    print("\n🎉 Тестирование завершено!")

if __name__ == "__main__":
    # Проверяем доступность API
    try:
        response = requests.get(f"{API_BASE_URL}/")
        if response.status_code == 200:
            print(f"🌐 API доступен: {API_BASE_URL}")
            test_full_workflow()
        else:
            print(f"❌ API недоступен: {response.status_code}")
    except requests.exceptions.ConnectionError:
        print(f"❌ Невозможно подключиться к API: {API_BASE_URL}")
        print("   Убедитесь, что FastAPI сервер запущен")
