from typing import Dict, Any
from db.supabase_client import db
from services.llm_service import llm_service
from services.rag_service import rag_service
from mcp_tools.budget import budget_tool
from datetime import datetime

class DashboardAgent:
    def get_dashboard_data(self, project_id: str) -> Dict[str, Any]:
        project = db.get_project(project_id)
        if not project:
            return {"status": "error", "message": "Project not found"}

        expenses = db.get_project_expenses(project_id)
        stats = db.get_project_stats(project_id)
        decisions = db.get_project_decisions(project_id)

        enriched_expenses = []
        for expense in expenses:
            similar = rag_service.find_similar_expenses(
                project_id, expense.description, limit=3
            )
            enriched_expenses.append({
                "expense_id": expense.expense_id,
                "type": expense.type.value,
                "amount": expense.amount,
                "description": expense.description,
                "status": expense.status.value,
                "risk_score": expense.risk_score,
                "flags": expense.flags,
                "decision": expense.decision,
                "created_at": expense.created_at.isoformat(),
                "similar_expenses": similar
            })

        enriched_expenses.sort(key=lambda x: x["risk_score"], reverse=True)

        return {
            "status": "success",
            "project": {
                "project_id": project.project_id,
                "name": project.name,
                "description": project.description,
                "budget": project.budget,
                "spent": project.spent
            },
            "summary": {
                "total_spent": stats.get("total_spent"),
                "budget": stats.get("budget"),
                "remaining": stats.get("remaining"),
                "spent_percentage": stats.get("spent_percentage"),
                "pending_count": stats.get("pending_count"),
                "approved_count": stats.get("approved_count"),
                "rejected_count": stats.get("rejected_count"),
                "low_risk_count": stats.get("low_risk_count"),
                "medium_risk_count": stats.get("medium_risk_count"),
                "high_risk_count": stats.get("high_risk_count")
            },
            "expenses": enriched_expenses,
            "recent_decisions": [
                {
                    "decision_id": d.decision_id,
                    "expense_id": d.expense_id,
                    "decision": d.decision.value,
                    "created_at": d.created_at.isoformat()
                }
                for d in decisions[-10:]
            ]
        }

    def get_insights(self, project_id: str) -> Dict[str, Any]:
        project = db.get_project(project_id)
        if not project:
            return {"status": "error", "message": "Project not found"}

        expenses = db.get_project_expenses(project_id)
        stats = db.get_project_stats(project_id)

        project_data = {
            "budget": project.budget,
            "spent": project.spent,
            "remaining": stats.get("remaining")
        }

        expense_list = [
            {
                "type": e.type.value,
                "amount": e.amount,
                "description": e.description,
                "status": e.status.value
            }
            for e in expenses
        ]

        insights = llm_service.generate_project_insights(project_data, expense_list)

        return {
            "status": "success",
            "insights": insights,
            "generated_at": datetime.utcnow().isoformat()
        }

    def get_forecast(self, project_id: str, progress_percent: float = 50) -> Dict[str, Any]:
        project = db.get_project(project_id)
        if not project:
            return {"status": "error", "message": "Project not found"}

        expenses = db.get_project_expenses(project_id)
        stats = db.get_project_stats(project_id)

        project_data = {
            "budget": project.budget,
            "spent": project.spent,
            "remaining": stats.get("remaining")
        }

        expense_list = [
            {
                "type": e.type.value,
                "amount": e.amount,
                "description": e.description,
                "status": e.status.value
            }
            for e in expenses
        ]

        forecast = llm_service.generate_forecast(project_data, expense_list)

        budget_forecast = budget_tool.forecast_budget(
            project.budget,
            project.spent,
            expense_list,
            progress_percent
        )

        return {
            "status": "success",
            "forecast": {
                "current_spent": project.spent,
                "estimated_remaining": forecast.get("estimated_remaining"),
                "projected_final": forecast.get("projected_final"),
                "budget": project.budget,
                "overrun": forecast.get("projected_final", 0) - project.budget,
                "confidence": forecast.get("confidence", 0.5),
                "status": forecast.get("status", "Unknown")
            },
            "budget_forecast": budget_forecast,
            "reasoning": forecast.get("reasoning", "")
        }

dashboard_agent = DashboardAgent()
