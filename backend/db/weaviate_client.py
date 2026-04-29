import weaviate
from weaviate.classes.init import Auth
from weaviate.classes.config import Configure, Property, DataType
from config import WEAVIATE_URL, WEAVIATE_API_KEY

class WeaviateManager:
    """Manages Weaviate connection and schema operations"""
    
    _instance = None
    
    def __new__(cls):
        if cls._instance is None:
            cls._instance = super().__new__(cls)
            cls._instance._initialized = False
        return cls._instance
    
    def __init__(self):
        if self._initialized:
            return
        
        try:
            self.client = weaviate.connect_to_weaviate_cloud(
                cluster_url=WEAVIATE_URL,
                auth_credentials=Auth.api_key(WEAVIATE_API_KEY),
            )
            
            if not self.client.is_ready():
                print("WARNING: Weaviate cluster is not ready")
            
            self._initialize_schema()
            self._initialized = True
        except Exception as e:
            print(f"WARNING: Failed to connect to Weaviate (it may be waking up from sleep): {e}")
            self.client = None
            self._initialized = False
    
    def _initialize_schema(self):
        """Initialize Weaviate schema for expense tracking"""
        # Try to create collections, ignore if they already exist
        try:
            self.client.collections.create(
                name="Expense",
                properties=[
                    Property(name="expenseId", data_type=DataType.TEXT),
                    Property(name="projectId", data_type=DataType.TEXT),
                    Property(name="contractorId", data_type=DataType.TEXT),
                    Property(name="type", data_type=DataType.TEXT),
                    Property(name="amount", data_type=DataType.NUMBER),
                    Property(name="description", data_type=DataType.TEXT),
                    Property(name="status", data_type=DataType.TEXT),
                    Property(name="createdAt", data_type=DataType.DATE),
                    Property(name="updatedAt", data_type=DataType.DATE),
                    Property(name="metadata", data_type=DataType.TEXT),
                ],
                vectorizer_config=Configure.Vectorizer.text2vec_openai()
            )
        except Exception as e:
            if "already exists" not in str(e):
                pass  # Collection already exists, that's fine
        
        try:
            self.client.collections.create(
                name="Project",
                properties=[
                    Property(name="projectId", data_type=DataType.TEXT),
                    Property(name="homeownerId", data_type=DataType.TEXT),
                    Property(name="name", data_type=DataType.TEXT),
                    Property(name="budget", data_type=DataType.NUMBER),
                    Property(name="spent", data_type=DataType.NUMBER),
                    Property(name="phases", data_type=DataType.TEXT),
                    Property(name="createdAt", data_type=DataType.DATE),
                ],
                vectorizer_config=Configure.Vectorizer.text2vec_openai()
            )
        except Exception as e:
            if "already exists" not in str(e):
                pass  # Collection already exists, that's fine
    
    def get_client(self):
        """Get Weaviate client"""
        return self.client
    
    def close(self):
        """Close connection"""
        if self.client:
            self.client.close()
            self._initialized = False

# Singleton instance
weaviate_manager = WeaviateManager()
