from typing import Optional, Dict, Any, List
import json
from config import OPENAI_API_KEY, OPENAI_MODEL, GROQ_API_KEY, GROQ_MODEL

class LLMService:
    """LLM Service with OpenAI primary and Groq fallback"""

    def __init__(self):
        self.openai_available = bool(OPENAI_API_KEY)
        self.groq_available = bool(GROQ_API_KEY)

        if self.openai_available:
            from openai import OpenAI
            self.openai_client = OpenAI(api_key=OPENAI_API_KEY)
            self.openai_model = OPENAI_MODEL
        else:
            self.openai_client = None

        if self.groq_available:
            from groq import Groq
            self.groq_client = Groq(api_key=GROQ_API_KEY)
            self.groq_model = GROQ_MODEL
        else:
            self.groq_client = None

    def _call_llm(self, prompt: str, max_tokens: int = 500) -> str:
        """Call LLM with fallback logic"""
        try:
            if self.openai_available:
                response = self.openai_client.chat.completions.create(
                    model=self.openai_model,
                    messages=[{"role": "user", "content": prompt}],
                    max_tokens=max_tokens,
                    temperature=0.7
                )
                return response.choices[0].message.content
        except Exception as e:
            print(f"OpenAI error: {str(e)}")

        try:
            if self.groq_available:
                response = self.groq_client.chat.completions.create(
                    model=self.groq_model,
                    messages=[{"role": "user", "content": prompt}],
                    max_tokens=max_tokens,
                    temperature=0.7
                )
                return response.choices[0].message.content
        except Exception as e:
            print(f"Groq error: {str(e)}")

        return "Unable to generate response"

    def generate_risk_analysis(
        self,
        expense_data: Dict[str, Any],
        similar_expenses: List[Dict[str, Any]],
        market_price: Optional[float] = None,
        budget_info: Optional[Dict[str, Any]] = None
    ) -> Dict[str, Any]:
        """Generate risk analysis for an expense"""

        prompt = f"""Analyze this construction expense and provide a risk assessment.

EXPENSE DETAILS:
- Type: {expense_data.get('type')}
- Amount: ₹{expense_data.get('amount')}
- Description: {expense_data.get('description')}
- Category Data: {expense_data.get('category_data')}

SIMILAR HISTORICAL EXPENSES:
{self._format_similar_expenses(similar_expenses)}

MARKET INFORMATION:
- Market Price: ₹{market_price if market_price else 'N/A'}

BUDGET INFORMATION:
- Total Budget: ₹{budget_info.get('budget') if budget_info else 'N/A'}
- Already Spent: ₹{budget_info.get('spent') if budget_info else 'N/A'}
- Remaining: ₹{budget_info.get('remaining') if budget_info else 'N/A'}

Provide your analysis in this exact JSON format:
{{
    "risk_score": <0-100>,
    "recommendation": "<APPROVE|NEGOTIATE|REJECT>",
    "flags": [<list of flags like "WAGE_ANOMALY", "PRICE_DEVIATION", etc>],
    "explanation": "<brief explanation>",
    "suggestions": [<list of suggestions if any>]
}}

Be concise and practical."""

        response_text = self._call_llm(prompt, max_tokens=500)

        try:
            result = json.loads(response_text)
            return result
        except:
            return {
                "risk_score": 50,
                "recommendation": "NEGOTIATE",
                "flags": ["ANALYSIS_ERROR"],
                "explanation": "Could not analyze expense",
                "suggestions": []
            }

    def generate_negotiation_message(
        self,
        expense_data: Dict[str, Any],
        risk_score: float,
        flags: List[str]
    ) -> str:
        """Generate a negotiation message for the contractor"""

        prompt = f"""Generate a professional negotiation message for a contractor about their expense.

EXPENSE:
- Type: {expense_data.get('type')}
- Amount: ₹{expense_data.get('amount')}
- Description: {expense_data.get('description')}

RISK SCORE: {risk_score}/100
FLAGS: {', '.join(flags)}

Generate a concise, professional message that:
1. Acknowledges the expense
2. Explains the concern
3. Suggests a reasonable adjustment
4. Remains respectful and collaborative

Keep it under 100 words."""

        return self._call_llm(prompt, max_tokens=200)

    def generate_project_insights(
        self,
        project_data: Dict[str, Any],
        expenses: List[Dict[str, Any]]
    ) -> List[str]:
        """Generate AI insights for a project"""

        prompt = f"""Analyze this construction project and provide 3-5 actionable insights.

PROJECT:
- Budget: ₹{project_data.get('budget')}
- Spent: ₹{project_data.get('spent')}
- Remaining: ₹{project_data.get('remaining')}
- Expense Count: {len(expenses)}

EXPENSE BREAKDOWN:
{self._format_expense_summary(expenses)}

Provide insights that help the homeowner:
1. Optimize spending
2. Identify risks
3. Plan better
4. Save money

Format as a JSON array of strings, each insight 1-2 sentences."""

        response_text = self._call_llm(prompt, max_tokens=500)

        try:
            insights = json.loads(response_text)
            return insights if isinstance(insights, list) else [str(insights)]
        except:
            return ["Unable to generate insights at this time"]

    def generate_forecast(
        self,
        project_data: Dict[str, Any],
        expenses: List[Dict[str, Any]]
    ) -> Dict[str, Any]:
        """Generate cost forecast for a project"""

        prompt = f"""Forecast the final cost of this construction project.

PROJECT:
- Budget: ₹{project_data.get('budget')}
- Current Spent: ₹{project_data.get('spent')}
- Remaining Budget: ₹{project_data.get('remaining')}
- Total Expenses: {len(expenses)}

EXPENSE ANALYSIS:
{self._format_expense_summary(expenses)}

Based on spending patterns, provide a forecast in this JSON format:
{{
    "estimated_remaining": <estimated remaining expenses>,
    "projected_final": <total projected cost>,
    "confidence": <0.0-1.0>,
    "status": "<On Track|At Risk|Over Budget>",
    "reasoning": "<brief explanation>"
}}"""

        response_text = self._call_llm(prompt, max_tokens=300)

        try:
            result = json.loads(response_text)
            return result
        except:
            return {
                "estimated_remaining": project_data.get('remaining', 0),
                "projected_final": project_data.get('budget', 0),
                "confidence": 0.5,
                "status": "Unknown",
                "reasoning": "Unable to forecast"
            }

    def answer_project_question(
        self,
        question: str,
        project_context: Dict[str, Any],
        relevant_expenses: List[Dict[str, Any]]
    ) -> str:
        """Answer a question about the project using RAG context"""

        prompt = f"""Answer this question about a construction project based on the provided context.

QUESTION: {question}

PROJECT CONTEXT:
- Budget: ₹{project_context.get('budget')}
- Spent: ₹{project_context.get('spent')}
- Remaining: ₹{project_context.get('remaining')}

RELEVANT EXPENSES:
{self._format_expense_summary(relevant_expenses)}

Provide a helpful, concise answer based on the context. If you don't have enough information, say so."""

        return self._call_llm(prompt, max_tokens=300)

    # ========================================================================
    # HELPER METHODS
    # ========================================================================

    def _format_similar_expenses(self, expenses: List[Dict[str, Any]]) -> str:
        """Format similar expenses for prompt"""
        if not expenses:
            return "No similar expenses found"

        formatted = []
        for exp in expenses[:5]:  # Top 5
            formatted.append(
                f"- {exp.get('type')}: ₹{exp.get('amount')} - {exp.get('description')}"
            )
        return "\n".join(formatted)

    def _format_expense_summary(self, expenses: List[Dict[str, Any]]) -> str:
        """Format expense summary for prompt"""
        if not expenses:
            return "No expenses"

        by_type = {}
        for exp in expenses:
            exp_type = exp.get('type', 'unknown')
            if exp_type not in by_type:
                by_type[exp_type] = []
            by_type[exp_type].append(exp.get('amount', 0))

        summary = []
        for exp_type, amounts in by_type.items():
            total = sum(amounts)
            count = len(amounts)
            avg = total / count if count > 0 else 0
            summary.append(f"- {exp_type}: {count} expenses, ₹{total} total, ₹{avg:.0f} avg")

        return "\n".join(summary)


# Global instance
llm_service = LLMService()
