import asyncio
import datetime
from data_broker_client import connect, send

# Command constants (taken from the Request enum in src/net/client.rs)
CMD_ENQUEUE = 1
CMD_DEQUEUE = 2
CMD_CREATE_Q = 3
CMD_Delete_Q = 4
CMD_Peek_M = 5
CMD_Delete_M = 6
CMD_Succeeded = 7
CMD_Failed = 8
CMD_Requeue = 9
CMD_Update_M = 10

async def main():
    server_url = "localhost:4000"
    queue_name = "test_queue"

    try:
        print(f"Attempting to connect to {server_url}...")
        # The connect function returns a PyBrokerClient instance
        client = await connect(server_url)
        print("Connection successfully established!\n")

        # 1. Create a queue (CreateQ)
        print(f"Creating queue '{queue_name}'...")
        # Passing an empty payload (b"") since creating a queue doesn't require data
        await send(client, CMD_CREATE_Q, b"", queue_name)
        print("Queue successfully created!\n")

        # 2. Enqueue a message
        now = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        message_text = f"Hello from Claude! Current time: {now}"
        print(f"Sending message: '{message_text}'")

        # Convert string to bytes since Rust expects Vec<u8>
        payload_in = message_text.encode('utf-8')
        await send(client, CMD_ENQUEUE, payload_in, queue_name)
        print("Message successfully enqueued!\n")

        # 3. Dequeue the message
        print("Retrieving message from the queue...")
        # Rust returns Vec<u8>, which PyO3 might convert to list[int] or bytes
        payload_out = await send(client, CMD_DEQUEUE, b"", queue_name)

        # Wrap in bytes() just in case PyO3 returns a list of integers
        if isinstance(payload_out, list):
            payload_out = bytes(payload_out)

        decoded_message = payload_out.decode('utf-8')
        print(f"Dequeued message: '{decoded_message}'")

	# 4. List queue
        payload_out = await send(client, CMD_Peek_M, b"", queue_name)

        # Wrap in bytes() just in case PyO3 returns a list of integers
        if isinstance(payload_out, list):
            payload_out = bytes(payload_out)

        decoded_message = str(payload_out)
        print(f"List: '{decoded_message}'")

	# 5. ACK
        payload_out = await send(client, CMD_Succeeded, b"", queue_name)

        # Wrap in bytes() just in case PyO3 returns a list of integers
        if isinstance(payload_out, list):
            payload_out = bytes(payload_out)

        decoded_message = payload_out.decode('utf-8')
        print(f"ACK: '{decoded_message}'")


	# 6. List queue again
        payload_out = await send(client, CMD_Peek_M, b"", queue_name)

        # Wrap in bytes() just in case PyO3 returns a list of integers
        if isinstance(payload_out, list):
            payload_out = bytes(payload_out)

        decoded_message = payload_out.decode('utf-8')
        print(f"List: '{decoded_message}'")

    except RuntimeError as e:
        print(f"\nRuntime error: {e}")
    except Exception as e:
        print(f"\nUnknown error: {e}")

if __name__ == "__main__":
    asyncio.run(main())
