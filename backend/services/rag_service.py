import weaviate
from typing import List, Dict, Any, Optional
from db.weaviate_client import weaviate_manager
from db.supabase_client import db

class RAGService:
    def __init__(self):
        """Initialize RAG service utilizing Weaviate"""
        self.weaviate = weaviate_manager.get_client()

    def store_expense(self, expense: Dict[str, Any]):
        """Store expense in Weaviate for later semantic search"""
        if not self.weaviate:
            return

        collection = self.weaviate.collections.get("Expense")
        
        # Convert properties to basic types
        properties = {
            "expenseId": expense.get("expense_id"),
            "projectId": expense.get("project_id"),
            "contractorId": expense.get("contractor_id"),
            "type": expense.get("type"),
            "amount": float(expense.get("amount", 0)),
            "description": expense.get("description", ""),
            "status": expense.get("status", ""),
            "metadata": str(expense.get("category_data", {}))
        }
        
        # Insert into Weaviate
        collection.data.insert(properties=properties)

    def find_similar_expenses(
        self,
        project_id: str,
        expense_description: str,
        limit: int = 5
    ) -> List[Dict[str, Any]]:
        """Find similar expenses using Weaviate vector search"""
        if not self.weaviate:
            return []

        try:
            collection = self.weaviate.collections.get("Expense")
            
            # Use near_text for semantic search (Weaviate + OpenAI handles embeddings)
            # Filter by project_id to only search within the same project
            response = collection.query.near_text(
                query=expense_description,
                limit=limit,
                filters=weaviate.classes.query.Filter.by_property("projectId").equal(project_id),
                return_metadata=weaviate.classes.query.MetadataQuery(distance=True)
            )
            
            results = []
            for obj in response.objects:
                props = obj.properties
                distance = obj.metadata.distance if obj.metadata else 0.0
                similarity_score = 1.0 - distance  # approx conversion
                
                results.append({
                    "expense_id": props.get("expenseId"),
                    "type": props.get("type"),
                    "amount": props.get("amount"),
                    "description": props.get("description"),
                    "status": props.get("status"),
                    "similarity_score": similarity_score
                })
                
            return results
        except Exception as e:
            print(f"Weaviate search error: {str(e)}")
            return []

    def get_project_context(self, project_id: str) -> Dict[str, Any]:
        """Get comprehensive context about a project"""
        project = db.get_project(project_id)
        if not project:
            return {}

        expenses = db.get_project_expenses(project_id)
        stats = db.get_project_stats(project_id)

        by_type = {}
        for expense in expenses:
            exp_type = expense.type.value
            if exp_type not in by_type:
                by_type[exp_type] = []
            by_type[exp_type].append({
                "amount": expense.amount,
                "status": expense.status.value,
                "description": expense.description
            })

        return {
            "project_id": project.project_id,
            "name": project.name,
            "description": project.description,
            "budget": project.budget,
            "spent": project.spent,
            "remaining": stats.get("remaining", 0),
            "stats": stats,
            "expenses_by_type": by_type,
            "total_expenses": len(expenses)
        }

# Global instance
rag_service = RAGService()
