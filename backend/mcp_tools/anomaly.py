from typing import Dict, Any, List
import statistics

class AnomalyTool:
    """MCP Tool for anomaly detection"""

    def detect_expense_anomaly(
        self,
        current_expense: Dict[str, Any],
        similar_expenses: List[Dict[str, Any]]
    ) -> Dict[str, Any]:
        """Detect anomalies in expense compared to similar ones"""

        if not similar_expenses:
            return {
                "anomaly_detected": False,
                "reason": "No similar expenses to compare"
            }

        current_amount = current_expense.get("amount", 0)
        similar_amounts = [e.get("amount", 0) for e in similar_expenses]

        # Calculate statistics
        mean = statistics.mean(similar_amounts)
        stdev = statistics.stdev(similar_amounts) if len(similar_amounts) > 1 else 0

        # Check if current is outlier (more than 2 std devs away)
        if stdev > 0:
            z_score = abs((current_amount - mean) / stdev)
        else:
            z_score = 0

        is_outlier = z_score > 2
        deviation_percent = ((current_amount - mean) / mean * 100) if mean > 0 else 0

        flags = []
        if is_outlier:
            flags.append("STATISTICAL_OUTLIER")
        if deviation_percent > 30:
            flags.append("SIGNIFICANT_DEVIATION")
        if deviation_percent > 50:
            flags.append("EXTREME_DEVIATION")

        return {
            "anomaly_detected": is_outlier or abs(deviation_percent) > 30,
            "current_amount": current_amount,
            "similar_expenses_avg": mean,
            "similar_expenses_count": len(similar_amounts),
            "deviation_percent": deviation_percent,
            "z_score": z_score,
            "is_outlier": is_outlier,
            "flags": flags,
            "severity": self._get_severity(z_score, deviation_percent)
        }

    def detect_spending_pattern_anomaly(
        self,
        project_expenses: List[Dict[str, Any]],
        expense_type: str
    ) -> Dict[str, Any]:
        """Detect anomalies in spending patterns"""

        # Filter by type
        type_expenses = [e for e in project_expenses if e.get("type") == expense_type]

        if len(type_expenses) < 2:
            return {
                "pattern_anomaly": False,
                "reason": "Insufficient data"
            }

        amounts = [e.get("amount", 0) for e in type_expenses]

        # Calculate trend
        if len(amounts) >= 3:
            recent_avg = statistics.mean(amounts[-3:])
            earlier_avg = statistics.mean(amounts[:-3])
            trend_change = ((recent_avg - earlier_avg) / earlier_avg * 100) if earlier_avg > 0 else 0
        else:
            trend_change = 0

        # Check for unusual increase
        is_anomalous = abs(trend_change) > 25

        return {
            "pattern_anomaly": is_anomalous,
            "expense_type": expense_type,
            "total_expenses": len(type_expenses),
            "recent_avg": recent_avg if len(amounts) >= 3 else amounts[-1],
            "earlier_avg": earlier_avg if len(amounts) >= 3 else amounts[0],
            "trend_change_percent": trend_change,
            "flags": ["SPENDING_TREND_ANOMALY"] if is_anomalous else []
        }

    def detect_contractor_anomaly(
        self,
        contractor_expenses: List[Dict[str, Any]]
    ) -> Dict[str, Any]:
        """Detect anomalies in contractor behavior"""

        if not contractor_expenses:
            return {"anomaly_detected": False}

        # Check for patterns
        total_expenses = len(contractor_expenses)
        approved = len([e for e in contractor_expenses if e.get("status") == "approved"])
        rejected = len([e for e in contractor_expenses if e.get("status") == "rejected"])

        approval_rate = (approved / total_expenses * 100) if total_expenses > 0 else 0
        rejection_rate = (rejected / total_expenses * 100) if total_expenses > 0 else 0

        flags = []
        if rejection_rate > 30:
            flags.append("HIGH_REJECTION_RATE")
        if approval_rate > 95:
            flags.append("UNUSUALLY_HIGH_APPROVAL")

        # Check for frequent high-value expenses
        high_value = [e for e in contractor_expenses if e.get("amount", 0) > 50000]
        if len(high_value) > total_expenses * 0.3:
            flags.append("FREQUENT_HIGH_VALUE")

        return {
            "anomaly_detected": len(flags) > 0,
            "total_expenses": total_expenses,
            "approval_rate": approval_rate,
            "rejection_rate": rejection_rate,
            "high_value_count": len(high_value),
            "flags": flags
        }

    def detect_budget_anomaly(
        self,
        budget: float,
        spent: float,
        expense_count: int
    ) -> Dict[str, Any]:
        """Detect budget-related anomalies"""

        spent_percent = (spent / budget * 100) if budget > 0 else 0
        avg_expense = (spent / expense_count) if expense_count > 0 else 0

        flags = []
        if spent_percent > 90:
            flags.append("BUDGET_CRITICAL")
        elif spent_percent > 75:
            flags.append("BUDGET_WARNING")

        if expense_count > 0 and avg_expense > budget * 0.1:
            flags.append("HIGH_AVERAGE_EXPENSE")

        return {
            "anomaly_detected": len(flags) > 0,
            "budget": budget,
            "spent": spent,
            "spent_percent": spent_percent,
            "remaining": budget - spent,
            "average_expense": avg_expense,
            "expense_count": expense_count,
            "flags": flags
        }

    def detect_duplicate_expense(
        self,
        current_expense: Dict[str, Any],
        recent_expenses: List[Dict[str, Any]],
        time_window_hours: int = 24
    ) -> Dict[str, Any]:
        """Detect potential duplicate expenses"""

        current_amount = current_expense.get("amount", 0)
        current_desc = current_expense.get("description", "").lower()

        duplicates = []
        for expense in recent_expenses:
            exp_amount = expense.get("amount", 0)
            exp_desc = expense.get("description", "").lower()

            # Check for exact or near-exact matches
            amount_match = abs(exp_amount - current_amount) < 100  # Within ₹100
            desc_match = current_desc == exp_desc or (
                len(set(current_desc.split()) & set(exp_desc.split())) > 3
            )

            if amount_match and desc_match:
                duplicates.append(expense)

        return {
            "duplicate_detected": len(duplicates) > 0,
            "duplicate_count": len(duplicates),
            "duplicates": duplicates,
            "flags": ["POTENTIAL_DUPLICATE"] if duplicates else []
        }

    def _get_severity(self, z_score: float, deviation_percent: float) -> str:
        """Determine severity level"""

        if z_score > 3 or abs(deviation_percent) > 50:
            return "CRITICAL"
        elif z_score > 2 or abs(deviation_percent) > 30:
            return "HIGH"
        elif z_score > 1.5 or abs(deviation_percent) > 15:
            return "MEDIUM"
        else:
            return "LOW"


# Global instance
anomaly_tool = AnomalyTool()
