# Flutter App Architecture

## Overview

The app follows a clean architecture pattern with clear separation of concerns:

```
┌─────────────────────────────────────────────────────────┐
│                    UI Layer (Screens)                   │
│  HomeScreen → ProjectDetailScreen → ExpensesScreen     │
│                    ChatScreen                           │
└────────────────────┬────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────┐
│              State Management (Providers)               │
│  ProjectProvider ← → ChatProvider                       │
└────────────────────┬────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────┐
│                  Services Layer                         │
│              ApiService (HTTP Client)                   │
└────────────────────┬────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────┐
│                  Backend API                            │
│  Flask Server with RAG & MCP Tools                      │
└─────────────────────────────────────────────────────────┘
```

## Layer Details

### 1. UI Layer (Screens)

**Responsibility**: Display data and handle user interactions

**Screens**:
- `HomeScreen`: Project list
- `ProjectDetailScreen`: Project overview with tabs
- `ExpensesScreen`: Expense list and management
- `ChatScreen`: AI chat interface
- `AddExpenseScreen`: Expense creation form

**Characteristics**:
- Stateful/Stateless widgets
- Consume providers for data
- Handle navigation
- Show loading/error states

### 2. State Management Layer (Providers)

**Responsibility**: Manage application state and business logic

**Providers**:

#### ProjectProvider
```dart
- currentProject: Project?
- expenses: List<Expense>
- projectSummary: ProjectSummary?
- isLoading: bool
- error: String?

Methods:
- setCurrentProject(Project)
- fetchExpenses(projectId)
- createExpense(Expense)
- fetchProjectSummary(projectId)
```

#### ChatProvider
```dart
- messages: List<ChatMessage>
- isLoading: bool
- error: String?

Methods:
- sendMessage(message, projectId, queryType)
- clearMessages()
- clearError()
```

**Characteristics**:
- Extend `ChangeNotifier`
- Manage state mutations
- Handle API calls
- Notify listeners on changes

### 3. Services Layer

**Responsibility**: Handle API communication

**ApiService**:
- Singleton instance
- Dio HTTP client
- Request/response interceptors
- Error handling
- Logging

**Methods**:
```dart
// Chat
- sendMessage()
- analyzeExpense()
- getProjectSummary()
- analyzeBudget()
- getAnomalyReport()

// Expenses
- getExpenses()
- createExpense()

// Tools
- listTools()
- executeTool()
```

### 4. Models Layer

**Responsibility**: Define data structures

**Models**:
- `Expense`: Single expense data
- `ExpenseAnalysis`: Analysis results
- `Project`: Project data
- `ProjectSummary`: Project insights
- `ChatMessage`: Chat message

**Characteristics**:
- Immutable data classes
- JSON serialization/deserialization
- Type safety

## Data Flow

### Adding an Expense

```
AddExpenseScreen
    ↓
User fills form & taps "Add"
    ↓
ProjectProvider.createExpense(expense)
    ↓
ApiService.createExpense(expense)
    ↓
POST /api/expenses
    ↓
Backend processes & returns Expense
    ↓
Provider updates expenses list
    ↓
ExpensesScreen rebuilds with new expense
```

### Sending Chat Message

```
ChatScreen
    ↓
User types message & sends
    ↓
ChatProvider.sendMessage(message, projectId, queryType)
    ↓
Add user message to list
    ↓
ApiService.sendMessage(...)
    ↓
POST /api/chat/message
    ↓
Backend processes with RAG & returns response
    ↓
Add AI response to message list
    ↓
ChatScreen rebuilds with new messages
```

## State Management Flow

```
┌─────────────────────────────────────────┐
│         User Interaction                │
│    (Button tap, form submission)        │
└────────────────┬────────────────────────┘
                 │
┌────────────────▼────────────────────────┐
│      Provider Method Called             │
│   (e.g., createExpense, sendMessage)    │
└────────────────┬────────────────────────┘
                 │
┌────────────────▼────────────────────────┐
│    Set Loading State                    │
│    isLoading = true                     │
│    notifyListeners()                    │
└────────────────┬────────────────────────┘
                 │
┌────────────────▼────────────────────────┐
│    Call ApiService Method               │
│    (HTTP request to backend)            │
└────────────────┬────────────────────────┘
                 │
        ┌────────┴────────┐
        │                 │
    ┌───▼────┐      ┌────▼────┐
    │ Success│      │  Error  │
    └───┬────┘      └────┬────┘
        │                │
    ┌───▼────────────────▼────┐
    │  Update State           │
    │  - Set data             │
    │  - Clear error/loading  │
    │  - notifyListeners()    │
    └───┬────────────────────┘
        │
    ┌───▼────────────────────┐
    │  UI Rebuilds           │
    │  (Consumer widgets)    │
    └────────────────────────┘
```

## Error Handling

```
┌─────────────────────────────────────────┐
│         API Call Fails                  │
└────────────────┬────────────────────────┘
                 │
┌────────────────▼────────────────────────┐
│    Catch Exception                      │
│    - Network error                      │
│    - API error                          │
│    - Parsing error                      │
└────────────────┬────────────────────────┘
                 │
┌────────────────▼────────────────────────┐
│    Set Error State                      │
│    error = "Error message"              │
│    isLoading = false                    │
│    notifyListeners()                    │
└────────────────┬────────────────────────┘
                 │
┌────────────────▼────────────────────────┐
│    UI Shows Error                       │
│    - SnackBar message                   │
│    - Error widget                       │
│    - Retry button                       │
└────────────────────────────────────────┘
```

## Widget Tree Structure

```
MyApp
├── MultiProvider
│   ├── ApiService
│   ├── ProjectProvider
│   └── ChatProvider
└── MaterialApp
    └── HomeScreen
        ├── AppBar
        ├── ListView
        │   └── ProjectCard (multiple)
        │       └── InkWell
        │           └── ProjectDetailScreen
        │               ├── AppBar
        │               ├── BudgetSummary
        │               ├── TabNavigation
        │               └── TabContent
        │                   ├── ExpensesScreen
        │                   │   └── ListView
        │                   │       └── ExpenseCard (multiple)
        │                   └── ChatScreen
        │                       ├── QueryTypeSelector
        │                       ├── MessageList
        │                       │   └── ChatBubble (multiple)
        │                       └── InputArea
        └── FloatingActionButton
```

## Key Design Patterns

### 1. Provider Pattern
- Centralized state management
- Reactive updates
- Dependency injection

### 2. Repository Pattern
- ApiService acts as repository
- Abstracts data source
- Easy to mock for testing

### 3. Model-View-ViewModel (MVVM)
- Models: Data structures
- Views: UI screens
- ViewModels: Providers

### 4. Singleton Pattern
- ApiService: Single instance
- Providers: Single instance per app

## Performance Considerations

1. **Lazy Loading**: Expenses loaded on demand
2. **Pagination**: Can be added for large lists
3. **Caching**: Can use SharedPreferences
4. **Image Optimization**: Use cached_network_image
5. **Widget Rebuilds**: Use Consumer for selective rebuilds

## Testing Strategy

```
Unit Tests
├── Models (JSON serialization)
├── Providers (state changes)
└── Services (API calls)

Widget Tests
├── Screen rendering
├── User interactions
└── Navigation

Integration Tests
├── Full user flows
├── API integration
└── State management
```

## Future Improvements

1. **Offline Support**: Local database with Hive/Sqflite
2. **Real-time Updates**: WebSocket integration
3. **Advanced Caching**: Smart cache invalidation
4. **Performance**: Lazy loading, pagination
5. **Testing**: Comprehensive test coverage
6. **Analytics**: User behavior tracking
7. **Accessibility**: WCAG compliance
8. **Localization**: Multi-language support
