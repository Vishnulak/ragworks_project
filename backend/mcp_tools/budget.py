from typing import Dict, Any, List

class BudgetTool:
    """MCP Tool for budget management and forecasting"""

    def check_budget_impact(
        self,
        budget: float,
        current_spent: float,
        new_expense: float
    ) -> Dict[str, Any]:
        """Check if new expense impacts budget"""

        new_total = current_spent + new_expense
        remaining = budget - new_total
        spent_percent = (new_total / budget * 100) if budget > 0 else 0

        flags = []
        if remaining < 0:
            flags.append("BUDGET_EXCEEDED")
        elif remaining < budget * 0.1:
            flags.append("BUDGET_CRITICAL")
        elif remaining < budget * 0.25:
            flags.append("BUDGET_WARNING")

        return {
            "budget": budget,
            "current_spent": current_spent,
            "new_expense": new_expense,
            "new_total": new_total,
            "remaining": remaining,
            "spent_percent": spent_percent,
            "can_afford": remaining >= 0,
            "flags": flags
        }

    def forecast_budget(
        self,
        budget: float,
        current_spent: float,
        expenses: List[Dict[str, Any]],
        project_progress_percent: float = 50
    ) -> Dict[str, Any]:
        """Forecast final budget based on spending pattern"""

        if not expenses:
            return {
                "forecast": budget,
                "confidence": 0.0,
                "status": "INSUFFICIENT_DATA"
            }

        # Calculate spending rate
        spending_rate = current_spent / (project_progress_percent / 100) if project_progress_percent > 0 else 0

        # Estimate remaining expenses
        remaining_progress = 100 - project_progress_percent
        estimated_remaining = (spending_rate * (remaining_progress / 100)) - current_spent

        # Projected final cost
        projected_final = current_spent + estimated_remaining

        # Calculate confidence based on data points
        confidence = min(0.95, 0.5 + (len(expenses) * 0.05))

        # Determine status
        if projected_final > budget * 1.1:
            status = "OVER_BUDGET"
        elif projected_final > budget:
            status = "AT_RISK"
        else:
            status = "ON_TRACK"

        overrun = projected_final - budget

        return {
            "current_spent": current_spent,
            "estimated_remaining": max(0, estimated_remaining),
            "projected_final": projected_final,
            "budget": budget,
            "overrun": overrun,
            "overrun_percent": (overrun / budget * 100) if budget > 0 else 0,
            "confidence": confidence,
            "status": status,
            "project_progress_percent": project_progress_percent
        }

    def calculate_budget_alerts(
        self,
        budget: float,
        current_spent: float,
        expenses: List[Dict[str, Any]]
    ) -> Dict[str, Any]:
        """Generate budget alerts"""

        spent_percent = (current_spent / budget * 100) if budget > 0 else 0
        remaining = budget - current_spent

        alerts = []

        # Critical alerts
        if remaining < 0:
            alerts.append({
                "level": "CRITICAL",
                "message": f"Budget exceeded by ₹{abs(remaining):.0f}",
                "action": "Stop all non-essential expenses"
            })
        elif remaining < budget * 0.05:
            alerts.append({
                "level": "CRITICAL",
                "message": f"Only ₹{remaining:.0f} remaining (5% of budget)",
                "action": "Approve only essential expenses"
            })

        # Warning alerts
        if spent_percent > 75:
            alerts.append({
                "level": "WARNING",
                "message": f"75% of budget spent (₹{current_spent:.0f})",
                "action": "Review upcoming expenses carefully"
            })

        # Info alerts
        if spent_percent > 50:
            alerts.append({
                "level": "INFO",
                "message": f"50% of budget spent (₹{current_spent:.0f})",
                "action": "Monitor spending pace"
            })

        # Check for unusual spending patterns
        if len(expenses) > 0:
            avg_expense = current_spent / len(expenses)
            high_value = [e for e in expenses if e.get("amount", 0) > avg_expense * 2]

            if len(high_value) > len(expenses) * 0.3:
                alerts.append({
                    "level": "WARNING",
                    "message": f"High proportion of large expenses ({len(high_value)} out of {len(expenses)})",
                    "action": "Review high-value expenses for optimization"
                })

        return {
            "budget": budget,
            "spent": current_spent,
            "spent_percent": spent_percent,
            "remaining": remaining,
            "alerts": alerts,
            "alert_count": len(alerts)
        }

    def get_budget_breakdown(
        self,
        expenses: List[Dict[str, Any]]
    ) -> Dict[str, Any]:
        """Get budget breakdown by category"""

        breakdown = {}
        total = 0

        for expense in expenses:
            exp_type = expense.get("type", "unknown")
            amount = expense.get("amount", 0)

            if exp_type not in breakdown:
                breakdown[exp_type] = {
                    "total": 0,
                    "count": 0,
                    "average": 0
                }

            breakdown[exp_type]["total"] += amount
            breakdown[exp_type]["count"] += 1
            total += amount

        # Calculate percentages and averages
        for exp_type in breakdown:
            breakdown[exp_type]["average"] = (
                breakdown[exp_type]["total"] / breakdown[exp_type]["count"]
            )
            breakdown[exp_type]["percent"] = (
                breakdown[exp_type]["total"] / total * 100 if total > 0 else 0
            )

        return {
            "breakdown": breakdown,
            "total": total,
            "expense_count": len(expenses)
        }

    def recommend_budget_allocation(
        self,
        total_budget: float,
        project_type: str = "residential"
    ) -> Dict[str, Any]:
        """Recommend budget allocation by category"""

        # Standard allocations for residential construction
        allocations = {
            "residential": {
                "material": 0.40,
                "labor": 0.35,
                "equipment": 0.15,
                "transport": 0.10
            },
            "commercial": {
                "material": 0.35,
                "labor": 0.40,
                "equipment": 0.15,
                "transport": 0.10
            }
        }

        allocation = allocations.get(project_type.lower(), allocations["residential"])

        recommended = {}
        for category, percent in allocation.items():
            recommended[category] = {
                "percent": percent * 100,
                "amount": total_budget * percent
            }

        return {
            "project_type": project_type,
            "total_budget": total_budget,
            "recommended_allocation": recommended
        }

    def calculate_contingency(
        self,
        base_budget: float,
        contingency_percent: float = 10
    ) -> Dict[str, Any]:
        """Calculate contingency budget"""

        contingency_amount = base_budget * (contingency_percent / 100)
        total_with_contingency = base_budget + contingency_amount

        return {
            "base_budget": base_budget,
            "contingency_percent": contingency_percent,
            "contingency_amount": contingency_amount,
            "total_with_contingency": total_with_contingency
        }


# Global instance
budget_tool = BudgetTool()
