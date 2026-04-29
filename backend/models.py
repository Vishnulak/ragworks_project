from datetime import datetime
from enum import Enum
from typing import Optional, List, Dict, Any
from pydantic import BaseModel, Field

# ============================================================================
# ENUMS
# ============================================================================

class UserRole(str, Enum):
    CONTRACTOR = "contractor"
    HOMEOWNER = "homeowner"

class ExpenseStatus(str, Enum):
    PENDING = "pending"
    APPROVED = "approved"
    REJECTED = "rejected"
    NEGOTIATED = "negotiated"

class ExpenseType(str, Enum):
    MATERIAL = "material"
    LABOR = "labor"
    TRANSPORT = "transport"
    EQUIPMENT = "equipment"

class DecisionType(str, Enum):
    APPROVE = "approve"
    REJECT = "reject"
    NEGOTIATE = "negotiate"

# ============================================================================
# USER MODELS
# ============================================================================

class User(BaseModel):
    user_id: str
    name: str
    email: str
    role: UserRole
    phone: Optional[str] = None
    created_at: datetime = Field(default_factory=datetime.utcnow)

class AuthRequest(BaseModel):
    email: str
    password: str
    role: UserRole

class AuthResponse(BaseModel):
    user_id: str
    name: str
    email: str
    role: UserRole
    token: str

# ============================================================================
# PROJECT MODELS
# ============================================================================

class ProjectCreate(BaseModel):
    name: str
    description: str
    budget: float
    homeowner_id: str

class Project(BaseModel):
    project_id: str
    homeowner_id: str
    name: str
    description: str
    budget: float
    spent: float = 0.0
    status: str = "active"
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)

class ProjectDetails(Project):
    remaining: float
    spent_percentage: float
    expense_count: int

# ============================================================================
# EXPENSE MODELS
# ============================================================================

class ExpenseCreate(BaseModel):
    project_id: str
    contractor_id: str
    type: ExpenseType
    description: str
    amount: float
    category_data: Dict[str, Any]  # Category-specific fields
    bill_image_url: Optional[str] = None

class Expense(BaseModel):
    expense_id: str
    project_id: str
    contractor_id: str
    type: ExpenseType
    description: str
    amount: float
    status: ExpenseStatus
    risk_score: float = 0.0
    flags: List[str] = []
    decision: Optional[str] = None
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)

class ExpenseWithAnalysis(Expense):
    recommendation: str
    explanation: str
    similar_expenses: List[Dict[str, Any]] = []

# ============================================================================
# DECISION MODELS
# ============================================================================

class DecisionRequest(BaseModel):
    project_id: str
    expense_id: str
    decision: DecisionType
    notes: Optional[str] = None

class Decision(BaseModel):
    decision_id: str
    expense_id: str
    homeowner_id: str
    decision: DecisionType
    notes: Optional[str] = None
    created_at: datetime = Field(default_factory=datetime.utcnow)

# ============================================================================
# DASHBOARD MODELS
# ============================================================================

class DashboardSummary(BaseModel):
    total_spent: float
    budget: float
    remaining: float
    spent_percentage: float
    pending_count: int
    approved_count: int
    rejected_count: int
    low_risk_count: int
    medium_risk_count: int
    high_risk_count: int

class DashboardData(BaseModel):
    summary: DashboardSummary
    expenses: List[ExpenseWithAnalysis]
    recent_decisions: List[Decision]

# ============================================================================
# INSIGHTS MODELS
# ============================================================================

class Insight(BaseModel):
    title: str
    description: str
    category: str
    priority: str  # low, medium, high

class InsightsResponse(BaseModel):
    insights: List[Insight]
    generated_at: datetime = Field(default_factory=datetime.utcnow)

# ============================================================================
# FORECAST MODELS
# ============================================================================

class Forecast(BaseModel):
    current_spent: float
    estimated_remaining: float
    projected_final: float
    budget: float
    overrun: float
    confidence: float
    status: str  # "On Track", "At Risk", "Over Budget"

# ============================================================================
# CHAT MODELS
# ============================================================================

class ChatMessage(BaseModel):
    project_id: str
    user_id: str
    message: str
    context: Optional[Dict[str, Any]] = None

class ChatResponse(BaseModel):
    response: str
    sources: List[str] = []
    confidence: float = 0.0

# ============================================================================
# RESPONSE MODELS
# ============================================================================

class SuccessResponse(BaseModel):
    status: str = "success"
    data: Any
    message: Optional[str] = None

class ErrorResponse(BaseModel):
    status: str = "error"
    error: str
    details: Optional[Dict[str, Any]] = None
