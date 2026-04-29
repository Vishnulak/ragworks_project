# Expense Manager - Flutter Frontend

A Flutter mobile app for managing construction project expenses with AI-powered insights using RAG (Retrieval-Augmented Generation).

## Features

- **Project Management**: View and manage multiple construction projects
- **Expense Tracking**: Add and track expenses by type (labor, material, advance)
- **Budget Monitoring**: Real-time budget status and spending visualization
- **AI Chat**: Ask questions about project expenses and get intelligent insights
- **Expense Analysis**: Get AI-powered analysis of individual expenses
- **Budget Recommendations**: Receive budget optimization recommendations

## Project Structure

```
frontend/
├── lib/
│   ├── config/
│   │   └── api_config.dart          # API configuration
│   ├── models/
│   │   ├── expense_model.dart       # Expense data models
│   │   └── project_model.dart       # Project data models
│   ├── services/
│   │   └── api_service.dart         # API client
│   ├── providers/
│   │   ├── project_provider.dart    # Project state management
│   │   └── chat_provider.dart       # Chat state management
│   ├── screens/
│   │   ├── home_screen.dart         # Projects list
│   │   ├── project_detail_screen.dart # Project details
│   │   ├── expenses_screen.dart     # Expenses list
│   │   ├── chat_screen.dart         # AI chat interface
│   │   └── add_expense_screen.dart  # Add expense form
│   └── main.dart                    # App entry point
├── pubspec.yaml                     # Dependencies
└── README.md                        # This file
```

## Setup Instructions

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Backend API running on `http://localhost:5000`

### Installation

1. **Clone the repository**
   ```bash
   cd frontend
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Update API configuration** (if needed)
   Edit `lib/config/api_config.dart` to match your backend URL:
   ```dart
   static const String baseUrl = 'http://your-backend-url/api';
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## Key Screens

### Home Screen
- Displays list of projects
- Shows budget status with progress bars
- Quick access to project details

### Project Detail Screen
- Budget summary with spending breakdown
- Two tabs: Expenses and Chat
- Real-time budget tracking

### Expenses Screen
- List of all project expenses
- Filter by status (pending, approved, rejected)
- Add new expenses
- View expense details

### Chat Screen
- AI-powered Q&A about project expenses
- Multiple query types:
  - **General**: Basic questions
  - **Analysis**: Detailed analysis
  - **Recommendation**: Budget recommendations
  - **Summary**: Project summaries
- Message history
- Source attribution

### Add Expense Screen
- Support for multiple expense types:
  - **Labor**: Workers, days, daily wage
  - **Material**: Item, quantity
  - **Advance**: Prepayment
- Form validation
- Automatic calculation

## API Integration

The app communicates with the backend API for:

- **Chat Endpoints**
  - `POST /api/chat/message` - Send message
  - `POST /api/chat/expense-analysis/<id>` - Analyze expense
  - `GET /api/chat/project-summary/<id>` - Get project summary
  - `POST /api/chat/budget-analysis/<id>` - Analyze budget
  - `POST /api/chat/anomaly-report/<id>` - Get anomaly report

- **Expense Endpoints**
  - `GET /api/expenses` - List expenses
  - `POST /api/expenses` - Create expense

- **Tool Endpoints**
  - `GET /api/tools` - List available tools
  - `POST /api/tools/execute` - Execute tool

## State Management

The app uses **Provider** for state management:

- **ProjectProvider**: Manages project and expense data
- **ChatProvider**: Manages chat messages and AI responses

## Dependencies

- **http/dio**: HTTP client for API calls
- **provider**: State management
- **uuid**: Generate unique IDs
- **logger**: Logging
- **intl**: Internationalization
- **shared_preferences**: Local storage

## Error Handling

The app includes comprehensive error handling:
- Network error messages
- API error responses
- Form validation
- Loading states

## Future Enhancements

- [ ] Offline support with local caching
- [ ] Push notifications for budget alerts
- [ ] Export reports (PDF, Excel)
- [ ] Multi-language support
- [ ] Dark mode
- [ ] Advanced filtering and search
- [ ] Expense categorization
- [ ] Team collaboration features
- [ ] Real-time updates with WebSocket

## Troubleshooting

### API Connection Issues
- Ensure backend is running on `http://localhost:5000`
- Check network connectivity
- Verify API configuration in `api_config.dart`

### Build Issues
```bash
# Clean build
flutter clean
flutter pub get
flutter run
```

### Hot Reload Not Working
```bash
# Restart the app
flutter run
```

## Development

### Running Tests
```bash
flutter test
```

### Building Release
```bash
# Android
flutter build apk

# iOS
flutter build ios
```

## License

This project is part of the Expense Manager system.
