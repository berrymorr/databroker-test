import asyncio
from data_broker_client import connect

async def main():
    server_url = "localhost:4000"

    try:
        print(f"Попытка подключения к {server_url}...")
        await connect(server_url)
        print("Подключение успешно установлено!")
    except RuntimeError as e:
        print(f"Ошибка подключения: {e}")

if __name__ == "__main__":
    asyncio.run(main())

