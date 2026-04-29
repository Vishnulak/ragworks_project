from flask import Flask, request, jsonify
from flask_cors import CORS
from datetime import datetime
import uuid
from models import (
    User, Project, UserRole, ExpenseCreate, DecisionRequest,
    SuccessResponse, ErrorResponse
)
from db.supabase_client import db
from orchestrator import orchestrator

# ============================================================================
# FLASK APP SETUP
# ============================================================================

app = Flask(__name__)
CORS(app)

# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

def success_response(data, message=None):
    """Create success response"""
    return jsonify({
        "status": "success",
        "data": data,
        "message": message
    }), 200

def error_response(error, details=None, status_code=400):
    """Create error response"""
    return jsonify({
        "status": "error",
        "error": error,
        "details": details
    }), status_code

# ============================================================================
# HEALTH CHECK
# ============================================================================

@app.route("/health", methods=["GET"])
def health_check():
    """Health check endpoint"""
    return success_response({"status": "healthy", "timestamp": datetime.utcnow().isoformat()})

# ============================================================================
# AUTH ENDPOINTS
# ============================================================================

@app.route("/api/auth/register", methods=["POST"])
def register():
    """Register a new user using Supabase Auth"""
    try:
        data = request.json
        email = data.get("email")
        password = data.get("password")
        name = data.get("name")
        role = data.get("role")

        if not all([email, password, name, role]):
            return error_response("Missing required fields (email, password, name, role)")

        # Check if user exists in public table (optional safety check)
        if db.get_user_by_email(email):
            return error_response("User already exists", status_code=409)

        # Register user with Supabase Auth
        user, session = db.register_user_auth(email, password, name, role)

        return success_response({
            "user_id": user.user_id,
            "name": user.name,
            "email": user.email,
            "role": user.role.value,
            "token": session.access_token if session else None
        }, "User registered successfully")

    except Exception as e:
        return error_response(str(e), status_code=500)

@app.route("/api/auth/login", methods=["POST"])
def login():
    """Login user using Supabase Auth"""
    try:
        data = request.json
        email = data.get("email")
        password = data.get("password")
        role = data.get("role")

        if not all([email, password, role]):
            return error_response("Missing email, password, or role")

        # Login with Supabase Auth
        user, session = db.login_user_auth(email, password)
        
        if not user:
            return error_response("User not found", status_code=404)

        if user.role.value != role:
            return error_response("Role mismatch", status_code=401)

        return success_response({
            "user_id": user.user_id,
            "name": user.name,
            "email": user.email,
            "role": user.role.value,
            "token": session.access_token if session else None
        }, "Login successful")

    except Exception as e:
        return error_response(str(e), status_code=500)

# ============================================================================
# PROJECT ENDPOINTS
# ============================================================================

@app.route("/api/projects", methods=["POST"])
def create_project():
    """Create a new project (homeowner only)"""
    try:
        data = request.json
        homeowner_id = data.get("homeowner_id")
        name = data.get("name")
        description = data.get("description")
        budget = data.get("budget")

        if not all([homeowner_id, name, budget]):
            return error_response("Missing required fields")

        # Verify homeowner exists
        homeowner = db.get_user(homeowner_id)
        if not homeowner or homeowner.role != UserRole.HOMEOWNER:
            return error_response("Invalid homeowner", status_code=401)

        # Create project
        project_id = f"proj_{uuid.uuid4().hex[:12]}"
        project = Project(
            project_id=project_id,
            homeowner_id=homeowner_id,
            name=name,
            description=description,
            budget=budget
        )
        db.create_project(project)

        return success_response({
            "project_id": project.project_id,
            "name": project.name,
            "budget": project.budget,
            "code": project_id  # Project code for contractor
        }, "Project created successfully")

    except Exception as e:
        return error_response(str(e), status_code=500)

@app.route("/api/projects/join/<project_code>", methods=["POST"])
def join_project(project_code):
    """Contractor joins an existing project using a project code"""
    try:
        data = request.json
        contractor_id = data.get("contractor_id")

        if not contractor_id:
            return error_response("Missing contractor_id")

        # project_code is the project_id
        project = db.get_project(project_code)
        if not project:
            return error_response("Invalid project code", status_code=404)

        # Add contractor to project
        db.add_contractor_to_project(project_code, contractor_id)

        return success_response({
            "project_id": project.project_id,
            "name": project.name,
            "description": project.description,
            "budget": project.budget
        }, "Successfully joined project")

    except Exception as e:
        return error_response(str(e), status_code=500)

@app.route("/api/projects/<project_id>", methods=["GET"])
def get_project(project_id):
    """Get project details"""
    try:
        project = db.get_project(project_id)
        if not project:
            return error_response("Project not found", status_code=404)

        stats = db.get_project_stats(project_id)

        return success_response({
            "project_id": project.project_id,
            "name": project.name,
            "description": project.description,
            "budget": project.budget,
            "spent": project.spent,
            "remaining": stats.get("remaining"),
            "spent_percentage": stats.get("spent_percentage"),
            "created_at": project.created_at.isoformat()
        })

    except Exception as e:
        return error_response(str(e), status_code=500)

@app.route("/api/projects/<homeowner_id>/list", methods=["GET"])
def list_homeowner_projects(homeowner_id):
    """List all projects for a homeowner"""
    try:
        projects = db.get_homeowner_projects(homeowner_id)

        project_list = []
        for project in projects:
            stats = db.get_project_stats(project.project_id)
            project_list.append({
                "project_id": project.project_id,
                "name": project.name,
                "budget": project.budget,
                "spent": project.spent,
                "remaining": stats.get("remaining"),
                "spent_percentage": stats.get("spent_percentage")
            })

        return success_response(project_list)

    except Exception as e:
        return error_response(str(e), status_code=500)

@app.route("/api/projects/join/<project_code>", methods=["POST"])
def join_project(project_code):
    """Contractor joins project using project code"""
    try:
        data = request.json
        contractor_id = data.get("contractor_id")

        if not contractor_id:
            return error_response("Missing contractor_id")

        # Verify contractor exists
        contractor = db.get_user(contractor_id)
        if not contractor or contractor.role != UserRole.CONTRACTOR:
            return error_response("Invalid contractor", status_code=401)

        # Project code is same as project_id
        project = db.get_project(project_code)
        if not project:
            return error_response("Project not found", status_code=404)

        # Add contractor to project
        db.add_contractor_to_project(project_code, contractor_id)

        return success_response({
            "project_id": project.project_id,
            "name": project.name,
            "budget": project.budget,
            "description": project.description,
            "homeowner_id": project.homeowner_id
        }, "Successfully joined project")

    except Exception as e:
        return error_response(str(e), status_code=500)

# ============================================================================
# EXPENSE ENDPOINTS
# ============================================================================

@app.route("/api/expenses/submit", methods=["POST"])
def submit_expense():
    """Submit expense (contractor)"""
    try:
        data = request.json

        result = orchestrator.process_expense_submission(
            project_id=data.get("project_id"),
            contractor_id=data.get("contractor_id"),
            expense_type=data.get("type"),
            description=data.get("description"),
            amount=data.get("amount"),
            category_data=data.get("category_data", {}),
            bill_image_url=data.get("bill_image_url")
        )

        if result.get("status") == "error":
            return error_response(result.get("message"), result.get("details"))

        return success_response(result, "Expense submitted successfully")

    except Exception as e:
        return error_response(str(e), status_code=500)

@app.route("/api/dashboard/<project_id>", methods=["GET"])
def get_dashboard(project_id):
    """Get dashboard data (homeowner)"""
    try:
        result = orchestrator.get_dashboard_data(project_id)

        if result.get("status") == "error":
            return error_response(result.get("message"), status_code=404)

        return success_response(result)

    except Exception as e:
        return error_response(str(e), status_code=500)

@app.route("/api/contractor/dashboard/<project_id>/<contractor_id>", methods=["GET"])
def get_contractor_dashboard(project_id, contractor_id):
    """Get contractor dashboard (activities and submitted expenses)"""
    try:
        result = orchestrator.get_contractor_dashboard(project_id, contractor_id)

        if result.get("status") == "error":
            return error_response(result.get("message"), status_code=404)

        return success_response(result)

    except Exception as e:
        return error_response(str(e), status_code=500)

@app.route("/api/expenses/<expense_id>/decide", methods=["POST"])
def make_decision(expense_id):
    """Make decision on expense (homeowner)"""
    try:
        data = request.json

        result = orchestrator.make_decision(
            project_id=data.get("project_id"),
            expense_id=expense_id,
            decision=data.get("decision"),
            notes=data.get("notes")
        )

        if result.get("status") == "error":
            return error_response(result.get("message"))

        return success_response(result, "Decision recorded")

    except Exception as e:
        return error_response(str(e), status_code=500)

# ============================================================================
# INSIGHTS & FORECAST ENDPOINTS
# ============================================================================

@app.route("/api/insights/<project_id>", methods=["GET"])
def get_insights(project_id):
    """Get AI insights (homeowner)"""
    try:
        result = orchestrator.get_insights(project_id)

        if result.get("status") == "error":
            return error_response(result.get("message"), status_code=404)

        return success_response(result)

    except Exception as e:
        return error_response(str(e), status_code=500)

@app.route("/api/forecast/<project_id>", methods=["GET"])
def get_forecast(project_id):
    """Get cost forecast (homeowner)"""
    try:
        progress = request.args.get("progress", 50, type=float)

        result = orchestrator.get_forecast(project_id, progress)

        if result.get("status") == "error":
            return error_response(result.get("message"), status_code=404)

        return success_response(result)

    except Exception as e:
        return error_response(str(e), status_code=500)

# ============================================================================
# CHAT ENDPOINTS
# ============================================================================

@app.route("/api/chat/ask", methods=["POST"])
def ask_question():
    """Ask question about project (homeowner)"""
    try:
        data = request.json
        project_id = data.get("project_id")
        question = data.get("question")

        if not project_id or not question:
            return error_response("Missing project_id or question")

        result = orchestrator.answer_question(project_id, question)

        if result.get("status") == "error":
            return error_response(result.get("message"), status_code=404)

        return success_response(result)

    except Exception as e:
        return error_response(str(e), status_code=500)

# ============================================================================
# ERROR HANDLERS
# ============================================================================

@app.errorhandler(404)
def not_found(error):
    return error_response("Endpoint not found", status_code=404)

@app.errorhandler(500)
def internal_error(error):
    return error_response("Internal server error", status_code=500)

# ============================================================================
# RUN APP
# ============================================================================

if __name__ == "__main__":
    app.run(host="0.0.0.0", debug=True, port=5000)
