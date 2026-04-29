from typing import Dict, Any
from db.supabase_client import db
from services.llm_service import llm_service
from services.rag_service import rag_service

class ChatAgent:
    def answer_question(
        self,
        project_id: str,
        question: str
    ) -> Dict[str, Any]:
        """
        Answer questions about project using RAG + LLM
        """
        project = db.get_project(project_id)
        if not project:
            return {"status": "error", "message": "Project not found"}

        # Get project context
        project_context = rag_service.get_project_context(project_id)

        # Search for relevant expenses
        relevant_expenses = rag_service.find_similar_expenses(
            project_id, question, limit=5
        )

        # Generate answer
        answer = llm_service.answer_project_question(
            question,
            project_context,
            relevant_expenses
        )

        return {
            "status": "success",
            "question": question,
            "answer": answer,
            "sources": [e.get("expense_id") for e in relevant_expenses]
        }

chat_agent = ChatAgent()
