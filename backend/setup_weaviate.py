import os
import weaviate
from weaviate.classes.init import Auth
from weaviate.classes.config import Property, DataType
from dotenv import load_dotenv

load_dotenv()

client = weaviate.connect_to_weaviate_cloud(
    cluster_url=os.getenv("WEAVIATE_URL"),
    auth_credentials=Auth.api_key(os.getenv("WEAVIATE_API_KEY")),
)

# Create collection (v4 correct syntax)
client.collections.create(
    name="Expense",
    properties=[
        Property(name="text", data_type=DataType.TEXT)
    ]
)

print("Collection created!")

client.close()