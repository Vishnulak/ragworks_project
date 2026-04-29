from typing import Dict, Any, Optional
import uuid
from models import Expense, ExpenseStatus, ExpenseType
from db.supabase_client import db
from services.llm_service import llm_service
from services.rag_service import rag_service
from mcp_tools.calculator import calculator_tool
from mcp_tools.market import market_tool
from mcp_tools.anomaly import anomaly_tool
from mcp_tools.budget import budget_tool

class ExpenseAgent:
    def process_submission(
        self,
        project_id: str,
        contractor_id: str,
        expense_type: str,
        description: str,
        amount: float,
        category_data: Dict[str, Any],
        bill_image_url: Optional[str] = None
    ) -> Dict[str, Any]:
        """
        Process expense submission using MCP tools and LLM
        """
        # Step 1: Validate calculation
        calc_result = calculator_tool.validate_expense_calculation(
            expense_type, amount, category_data
        )

        if not calc_result.get("is_valid"):
            return {
                "status": "error",
                "message": "Calculation validation failed",
                "details": calc_result
            }

        # Step 2: Get similar expenses for context (RAG via Weaviate)
        similar_expenses = rag_service.find_similar_expenses(
            project_id, description, limit=5
        )

        # Step 3: Check market prices
        item_name = category_data.get("item_name") or description
        market_check = market_tool.check_price_deviation(item_name, amount)

        # Step 4: Detect anomalies
        anomaly_check = anomaly_tool.detect_expense_anomaly(
            {"amount": amount, "description": description},
            [{"amount": e.get("amount"), "description": e.get("description")}
             for e in similar_expenses]
        )

        # Step 5: Check budget impact
        project = db.get_project(project_id)
        if not project:
            return {"status": "error", "message": "Project not found"}

        budget_check = budget_tool.check_budget_impact(
            project.budget, project.spent, amount
        )

        # Step 6: Generate risk analysis using LLM
        expense_data = {
            "type": expense_type,
            "amount": amount,
            "description": description,
            "category_data": category_data
        }

        budget_info = {
            "budget": project.budget,
            "spent": project.spent,
            "remaining": project.budget - project.spent
        }

        llm_analysis = llm_service.generate_risk_analysis(
            expense_data,
            similar_expenses,
            market_check.get("market_price") if market_check.get("found") else None,
            budget_info
        )

        # Compile flags
        flags = []
        flags.extend(calc_result.get("flags", []))
        flags.extend(market_check.get("flags", []))
        flags.extend(anomaly_check.get("flags", []))
        flags.extend(budget_check.get("flags", []))
        flags.extend(llm_analysis.get("flags", []))
        flags = list(set(flags))

        # Create expense record
        expense_id = f"exp_{uuid.uuid4().hex[:12]}"
        expense = Expense(
            expense_id=expense_id,
            project_id=project_id,
            contractor_id=contractor_id,
            type=ExpenseType(expense_type),
            description=description,
            amount=amount,
            status=ExpenseStatus.PENDING,
            risk_score=llm_analysis.get("risk_score", 50),
            flags=flags,
            decision=llm_analysis.get("recommendation", "NEGOTIATE")
        )

        # Store in Supabase
        db.create_expense(expense)

        # Store in Weaviate for future RAG searches
        rag_service.store_expense(expense.model_dump())

        return {
            "status": "success",
            "expense_id": expense_id,
            "decision": llm_analysis.get("recommendation"),
            "risk_score": llm_analysis.get("risk_score"),
            "flags": flags,
            "explanation": llm_analysis.get("explanation"),
            "suggestions": llm_analysis.get("suggestions", []),
            "analysis": {
                "calculation": calc_result,
                "market": market_check,
                "anomaly": anomaly_check,
                "budget": budget_check,
                "similar_expenses": similar_expenses
            }
        }

expense_agent = ExpenseAgent()
