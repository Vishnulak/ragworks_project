import json
from datetime import datetime
from typing import List, Optional, Dict, Any
from supabase import create_client, Client
from config import SUPABASE_URL, SUPABASE_KEY
from models import (
    User, Project, Expense, Decision, ExpenseStatus, UserRole
)

class SupabaseClient:
    def __init__(self):
        self.supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)

    # ========================================================================
    # USER OPERATIONS (AUTH)
    # ========================================================================

    def register_user_auth(self, email: str, password: str, name: str, role: str, phone: Optional[str] = None):
        # 1. Register with Supabase Auth
        auth_response = self.supabase.auth.sign_up({
            "email": email,
            "password": password
        })
        
        if not auth_response.user:
            raise Exception("Failed to create user in Auth")

        user_id = auth_response.user.id
        
        # 2. Insert into public.users table
        user = User(
            user_id=user_id,
            name=name,
            email=email,
            role=UserRole(role),
            phone=phone
        )
        
        self.supabase.table("users").insert({
            "user_id": user.user_id,
            "name": user.name,
            "email": user.email,
            "role": user.role.value,
            "phone": user.phone
        }).execute()
        
        return user, auth_response.session

    def login_user_auth(self, email: str, password: str):
        # Authenticate with Supabase
        auth_response = self.supabase.auth.sign_in_with_password({
            "email": email,
            "password": password
        })
        
        if not auth_response.user:
            raise Exception("Login failed")
            
        # Get public user profile
        user = self.get_user(auth_response.user.id)
        if not user:
            raise Exception("User profile not found in database")
            
        return user, auth_response.session

    def create_user(self, user: User) -> User:
        data = self.supabase.table("users").insert({
            "user_id": user.user_id,
            "name": user.name,
            "email": user.email,
            "role": user.role.value,
            "phone": user.phone
        }).execute()
        return user

    def get_user(self, user_id: str) -> Optional[User]:
        response = self.supabase.table("users").select("*").eq("user_id", user_id).execute()
        if len(response.data) > 0:
            return User(**response.data[0])
        return None

    def get_user_by_email(self, email: str) -> Optional[User]:
        response = self.supabase.table("users").select("*").eq("email", email).execute()
        if len(response.data) > 0:
            return User(**response.data[0])
        return None

    # ========================================================================
    # PROJECT OPERATIONS
    # ========================================================================

    def create_project(self, project: Project) -> Project:
        data = self.supabase.table("projects").insert({
            "project_id": project.project_id,
            "homeowner_id": project.homeowner_id,
            "name": project.name,
            "description": project.description,
            "budget": project.budget,
            "spent": project.spent,
            "status": project.status
        }).execute()
        return project

    def get_project(self, project_id: str) -> Optional[Project]:
        response = self.supabase.table("projects").select("*").eq("project_id", project_id).execute()
        if len(response.data) > 0:
            return Project(**response.data[0])
        return None

    def get_homeowner_projects(self, homeowner_id: str) -> List[Project]:
        response = self.supabase.table("projects").select("*").eq("homeowner_id", homeowner_id).execute()
        return [Project(**p) for p in response.data]

    def add_contractor_to_project(self, project_id: str, contractor_id: str):
        # Check if exists
        response = self.supabase.table("project_contractors").select("*").eq("project_id", project_id).eq("contractor_id", contractor_id).execute()
        if len(response.data) == 0:
            self.supabase.table("project_contractors").insert({
                "project_id": project_id,
                "contractor_id": contractor_id
            }).execute()

    def get_project_contractors(self, project_id: str) -> List[str]:
        response = self.supabase.table("project_contractors").select("contractor_id").eq("project_id", project_id).execute()
        return [item["contractor_id"] for item in response.data]

    def update_project_spent(self, project_id: str, amount: float):
        project = self.get_project(project_id)
        if project:
            new_spent = project.spent + amount
            self.supabase.table("projects").update({
                "spent": new_spent,
                "updated_at": datetime.utcnow().isoformat()
            }).eq("project_id", project_id).execute()

    # ========================================================================
    # EXPENSE OPERATIONS
    # ========================================================================

    def create_expense(self, expense: Expense) -> Expense:
        data = self.supabase.table("expenses").insert({
            "expense_id": expense.expense_id,
            "project_id": expense.project_id,
            "contractor_id": expense.contractor_id,
            "type": expense.type.value,
            "description": expense.description,
            "amount": expense.amount,
            "status": expense.status.value,
            "risk_score": expense.risk_score,
            "flags": expense.flags,
            "decision": expense.decision
        }).execute()
        self.add_contractor_to_project(expense.project_id, expense.contractor_id)
        return expense

    def get_expense(self, expense_id: str) -> Optional[Expense]:
        response = self.supabase.table("expenses").select("*").eq("expense_id", expense_id).execute()
        if len(response.data) > 0:
            return Expense(**response.data[0])
        return None

    def get_project_expenses(self, project_id: str) -> List[Expense]:
        response = self.supabase.table("expenses").select("*").eq("project_id", project_id).execute()
        return [Expense(**e) for e in response.data]

    def get_contractor_expenses(self, contractor_id: str) -> List[Expense]:
        response = self.supabase.table("expenses").select("*").eq("contractor_id", contractor_id).execute()
        return [Expense(**e) for e in response.data]

    def get_pending_expenses(self, project_id: str) -> List[Expense]:
        response = self.supabase.table("expenses").select("*").eq("project_id", project_id).eq("status", ExpenseStatus.PENDING.value).execute()
        return [Expense(**e) for e in response.data]

    def update_expense_status(self, expense_id: str, status: ExpenseStatus):
        self.supabase.table("expenses").update({
            "status": status.value,
            "updated_at": datetime.utcnow().isoformat()
        }).eq("expense_id", expense_id).execute()

    def update_expense_analysis(
        self,
        expense_id: str,
        risk_score: float,
        flags: List[str],
        recommendation: str
    ):
        self.supabase.table("expenses").update({
            "risk_score": risk_score,
            "flags": flags,
            "decision": recommendation,
            "updated_at": datetime.utcnow().isoformat()
        }).eq("expense_id", expense_id).execute()

    # ========================================================================
    # DECISION OPERATIONS
    # ========================================================================

    def create_decision(self, decision: Decision) -> Decision:
        data = self.supabase.table("decisions").insert({
            "decision_id": decision.decision_id,
            "expense_id": decision.expense_id,
            "homeowner_id": decision.homeowner_id,
            "decision": decision.decision.value,
            "notes": decision.notes
        }).execute()
        return decision

    def get_expense_decision(self, expense_id: str) -> Optional[Decision]:
        response = self.supabase.table("decisions").select("*").eq("expense_id", expense_id).execute()
        if len(response.data) > 0:
            return Decision(**response.data[0])
        return None

    def get_project_decisions(self, project_id: str) -> List[Decision]:
        # Simple implementation - first fetch expenses, then decisions
        expenses = self.get_project_expenses(project_id)
        if not expenses:
            return []
        
        expense_ids = [e.expense_id for e in expenses]
        response = self.supabase.table("decisions").select("*").in_("expense_id", expense_ids).execute()
        return [Decision(**d) for d in response.data]

    # ========================================================================
    # STATISTICS
    # ========================================================================

    def get_project_stats(self, project_id: str) -> Dict[str, Any]:
        expenses = self.get_project_expenses(project_id)
        project = self.get_project(project_id)

        if not project:
            return {}

        approved = [e for e in expenses if e.status == ExpenseStatus.APPROVED]
        pending = [e for e in expenses if e.status == ExpenseStatus.PENDING]
        rejected = [e for e in expenses if e.status == ExpenseStatus.REJECTED]

        total_spent = sum(e.amount for e in approved)
        remaining = project.budget - total_spent

        low_risk = [e for e in expenses if e.risk_score < 25]
        medium_risk = [e for e in expenses if 25 <= e.risk_score < 50]
        high_risk = [e for e in expenses if e.risk_score >= 50]

        return {
            "total_spent": total_spent,
            "budget": project.budget,
            "remaining": remaining,
            "spent_percentage": (total_spent / project.budget * 100) if project.budget > 0 else 0,
            "pending_count": len(pending),
            "approved_count": len(approved),
            "rejected_count": len(rejected),
            "low_risk_count": len(low_risk),
            "medium_risk_count": len(medium_risk),
            "high_risk_count": len(high_risk),
        }

    def get_expense_by_type(self, project_id: str, expense_type: str) -> List[Expense]:
        response = self.supabase.table("expenses").select("*").eq("project_id", project_id).eq("type", expense_type).execute()
        return [Expense(**e) for e in response.data]

    def get_expenses_in_range(self, project_id: str, min_amount: float, max_amount: float) -> List[Expense]:
        response = self.supabase.table("expenses").select("*").eq("project_id", project_id).gte("amount", min_amount).lte("amount", max_amount).execute()
        return [Expense(**e) for e in response.data]


# Global database instance
db = SupabaseClient()
