from typing import Dict, Any, Optional
import uuid
from db.supabase_client import db
from models import Decision, DecisionType, ExpenseStatus
from services.llm_service import llm_service
from agents.expense_agent import expense_agent
from agents.dashboard_agent import dashboard_agent
from agents.chat_agent import chat_agent

class Orchestrator:
    """Main orchestrator that delegates to simple task-specific agents"""

    def process_expense_submission(
        self,
        project_id: str,
        contractor_id: str,
        expense_type: str,
        description: str,
        amount: float,
        category_data: Dict[str, Any],
        bill_image_url: Optional[str] = None
    ) -> Dict[str, Any]:
        # Delegate to ExpenseAgent
        return expense_agent.process_submission(
            project_id, contractor_id, expense_type, description, 
            amount, category_data, bill_image_url
        )

    def get_dashboard_data(self, project_id: str) -> Dict[str, Any]:
        # Delegate to DashboardAgent
        return dashboard_agent.get_dashboard_data(project_id)

    def make_decision(
        self,
        project_id: str,
        expense_id: str,
        decision: str,
        notes: Optional[str] = None
    ) -> Dict[str, Any]:
        # Direct DB updates logic can stay in orchestrator or be in a DecisionAgent. 
        # For simplicity, keeping it here.
        expense = db.get_expense(expense_id)
        if not expense:
            return {"status": "error", "message": "Expense not found"}

        if expense.project_id != project_id:
            return {"status": "error", "message": "Expense not in this project"}

        if decision == "approve":
            db.update_expense_status(expense_id, ExpenseStatus.APPROVED)
            db.update_project_spent(project_id, expense.amount)
            message = "Expense approved"
        elif decision == "reject":
            db.update_expense_status(expense_id, ExpenseStatus.REJECTED)
            message = "Expense rejected"
        elif decision == "negotiate":
            db.update_expense_status(expense_id, ExpenseStatus.NEGOTIATED)
            # Generate negotiation message
            negotiation_msg = llm_service.generate_negotiation_message(
                {
                    "type": expense.type.value,
                    "amount": expense.amount,
                    "description": expense.description
                },
                expense.risk_score,
                expense.flags
            )
            message = negotiation_msg
        else:
            return {"status": "error", "message": "Invalid decision"}

        # Create decision record
        decision_id = f"dec_{uuid.uuid4().hex[:12]}"
        decision_record = Decision(
            decision_id=decision_id,
            expense_id=expense_id,
            homeowner_id=expense.project_id,  # Using project_id as placeholder
            decision=DecisionType(decision),
            notes=notes
        )
        db.create_decision(decision_record)

        return {
            "status": "success",
            "decision_id": decision_id,
            "expense_id": expense_id,
            "decision": decision,
            "message": message
        }

    def get_insights(self, project_id: str) -> Dict[str, Any]:
        return dashboard_agent.get_insights(project_id)

    def get_forecast(self, project_id: str, progress_percent: float = 50) -> Dict[str, Any]:
        return dashboard_agent.get_forecast(project_id, progress_percent)

    def answer_question(self, project_id: str, question: str) -> Dict[str, Any]:
        return chat_agent.answer_question(project_id, question)

    def get_contractor_dashboard(self, project_id: str, contractor_id: str) -> Dict[str, Any]:
        project = db.get_project(project_id)
        if not project:
            return {"status": "error", "message": "Project not found"}

        all_expenses = db.get_project_expenses(project_id)
        contractor_expenses = [e for e in all_expenses if e.contractor_id == contractor_id]

        pending = [e for e in contractor_expenses if e.status == ExpenseStatus.PENDING.value]
        approved = [e for e in contractor_expenses if e.status == ExpenseStatus.APPROVED.value]
        rejected = [e for e in contractor_expenses if e.status == ExpenseStatus.REJECTED.value]
        negotiated = [e for e in contractor_expenses if e.status == ExpenseStatus.NEGOTIATED.value]

        total_submitted = sum(e.amount for e in contractor_expenses)
        total_approved = sum(e.amount for e in approved)

        return {
            "status": "success",
            "project": {
                "project_id": project.project_id,
                "name": project.name,
                "budget": project.budget,
                "spent": project.spent
            },
            "contractor_stats": {
                "total_submitted": total_submitted,
                "total_approved": total_approved,
                "pending_count": len(pending),
                "approved_count": len(approved),
                "rejected_count": len(rejected),
                "negotiated_count": len(negotiated)
            },
            "expenses": [
                {
                    "expense_id": e.expense_id,
                    "type": e.type.value,
                    "amount": e.amount,
                    "description": e.description,
                    "status": e.status.value,
                    "risk_score": e.risk_score,
                    "flags": e.flags,
                    "decision": e.decision,
                    "created_at": e.created_at.isoformat()
                }
                for e in contractor_expenses
            ]
        }

orchestrator = Orchestrator()
