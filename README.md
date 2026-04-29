# Ragworks: Construction Project Expense Management

Ragworks is a comprehensive, multi-agent AI-powered platform for managing construction project expenses. It brings together homeowners and contractors in a unified ecosystem, providing real-time tracking, RAG-powered AI insights, and robust guardrails to ensure transparent and reliable project execution.

## 🚀 Key Features & Concept Coverage

This project implements advanced AI concepts to deliver a state-of-the-art management system:

### 1. MCP (Model Context Protocol)
The system leverages MCP to seamlessly connect LLM agents to specific external tools and contexts. Specialized MCP tools (in `backend/mcp_tools/`) include:
- **Anomaly Detection (`anomaly.py`)**: Identifies irregular spending patterns.
- **Budget Tracking (`budget.py`)**: Enforces budget constraints.
- **Market Pricing (`market.py`)**: Fetches and compares local market rates.
- **Calculator (`calculator.py`)**: Performs specialized financial computations.

### 2. RAG (Retrieval-Augmented Generation)
Weaviate vector database is integrated to provide rich, context-aware information retrieval. When homeowners ask questions or request forecasts, the system queries past project data, invoices, and market benchmarks to ground the AI responses in verifiable data.

### 3. Agentic Frameworks & Multi-Agent Systems
The backend employs a sophisticated multi-agent architecture (in `backend/agents/`):
- **Expense Agent**: Evaluates incoming expense submissions for fraud and accuracy.
- **Dashboard Agent**: Aggregates data and generates high-level insights.
- **Chat Agent**: Answers homeowner inquiries about project status.
These agents interact with each other and the orchestrator (`backend/orchestrator.py`) to automate decision-making.

### 4. Guardrails (Safety, Validation, Constraints)
Strict validation and constraints are enforced at both the API and Model layers:
- Pydantic models (`backend/models.py`) ensure strict schema enforcement.
- MCP constraints prevent agents from performing unauthorized destructive actions.
- Risk scoring thresholds automatically flag suspicious expenses before approval.

### 5. Observability
Comprehensive logging and tracing are embedded within the orchestrator and agents to monitor AI reasoning paths, tool execution times, and system health.

---

## 📁 Repository Structure

```
Ragworks/
├── backend/                  # Python Flask API & Agentic Engine
│   ├── agents/               # LLM Agents (Chat, Dashboard, Expense)
│   ├── db/                   # Supabase & Database clients
│   ├── mcp_tools/            # MCP implementations (Anomaly, Budget, etc.)
│   ├── services/             # Core business logic
│   ├── tests/                # Unit & Integration tests
│   ├── app.py                # Main Flask entry point
│   ├── orchestrator.py       # Multi-agent orchestrator
│   └── requirements.txt      # Python dependencies
├── frontend/                 # Flutter Mobile/Web Application
│   ├── lib/                  # Dart UI components, screens, and state
│   ├── test/                 # Frontend tests
│   └── pubspec.yaml          # Flutter dependencies
├── .gitignore                # Unified gitignore
└── README.md                 # This documentation
```

---

## 🛠️ Setup & Usage Instructions

### Prerequisites
- Python 3.9+
- Flutter SDK (3.0.0+)
- Supabase Project & Weaviate Instance

### Backend Setup
1. Navigate to the backend directory:
   ```bash
   cd backend
   ```
2. Create and activate a virtual environment:
   ```bash
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```
3. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```
4. Set up your `.env` file in the `backend/` directory:
   ```env
   SUPABASE_URL=your_supabase_url
   SUPABASE_KEY=your_supabase_anon_key
   WEAVIATE_URL=your_weaviate_url
   WEAVIATE_API_KEY=your_weaviate_api_key
   OPENAI_API_KEY=your_openai_api_key
   ```
5. Run the server:
   ```bash
   python app.py
   ```

### Frontend Setup
1. Navigate to the frontend directory:
   ```bash
   cd frontend
   ```
2. Fetch Flutter packages:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```

---

## 🧪 Testing

The project includes robust testing strategies:
- **Backend Unit Tests**: Found in `backend/tests/`, focusing on validating data models and agent workflows. Run using `python -m unittest discover backend/tests`.
- **Integration Tests**: Scripts like `backend/test_login.py` test end-to-end integration with Supabase Auth.
