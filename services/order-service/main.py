from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from motor.motor_asyncio import AsyncIOMotorClient
import pika
import json
import os
from typing import List

app = FastAPI()

# MongoDB connection
client = AsyncIOMotorClient(os.getenv("MONGODB_URI", "mongodb://mongo:27017"))
db = client.orders

# RabbitMQ connection
def get_rabbitmq_connection():
    try:
        connection = pika.BlockingConnection(
            pika.ConnectionParameters(host='rabbitmq')
        )
        return connection
    except pika.exceptions.AMQPConnectionError as e:
        print(f"Failed to connect to RabbitMQ: {e}")
        return None
    except Exception as e:
        print(f"Unexpected error connecting to RabbitMQ: {e}")
        return None

class Order(BaseModel):
    user_id: int
    items: List[str]
    total: float
    status: str = "pending"

class OrderResponse(BaseModel):
    id: str
    user_id: int
    items: List[str]
    total: float
    status: str

@app.post("/orders", response_model=OrderResponse)
async def create_order(order: Order):
    order_dict = order.dict()
    result = await db.orders.insert_one(order_dict)
    
    # Publish to message queue
    try:
        connection = get_rabbitmq_connection()
        if connection:
            channel = connection.channel()
            channel.queue_declare(queue='order_notifications')
            
            message = {
                "order_id": str(result.inserted_id),
                "user_id": order.user_id,
                "type": "order_created"
            }
            
            channel.basic_publish(
                exchange='',
                routing_key='order_notifications',
                body=json.dumps(message)
            )
            connection.close()
        else:
            print("Warning: Could not connect to RabbitMQ, notification not sent")
    except Exception as e:
        print(f"Failed to publish message: {e}")
    
    order_dict["id"] = str(result.inserted_id)
    return OrderResponse(**order_dict)

@app.get("/orders", response_model=List[OrderResponse])
async def get_orders():
    orders = []
    async for order in db.orders.find():
        order["id"] = str(order["_id"])
        del order["_id"]
        orders.append(OrderResponse(**order))
    return orders

@app.get("/health")
async def health_check():
    return {"status": "healthy"}