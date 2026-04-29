from datetime import datetime

def format_response(data, status='success', message=''):
    """Format successful response"""
    return {
        'status': status,
        'data': data,
        'message': message,
        'timestamp': datetime.now().isoformat()
    }

def parse_error(error, status='error'):
    """Format error response"""
    return {
        'status': status,
        'error': str(error),
        'timestamp': datetime.now().isoformat()
    }

def validate_expense_data(data):
    """Validate expense request data"""
    required_fields = ['projectId', 'contractorId', 'type', 'amount']
    
    errors = []
    for field in required_fields:
        if field not in data:
            errors.append(f"Missing required field: {field}")
    
    if data.get('amount', 0) <= 0:
        errors.append("Amount must be positive")
    
    valid_types = ['labor', 'material', 'misc', 'advance']
    if data.get('type') not in valid_types:
        errors.append(f"Type must be one of: {', '.join(valid_types)}")
    
    return {
        'valid': len(errors) == 0,
        'errors': errors
    }

def calculate_percentage(part, total):
    """Calculate percentage safely"""
    if total <= 0:
        return 0
    return round((part / total) * 100, 2)

def format_currency(amount):
    """Format amount as currency"""
    return f"₹{amount:,.2f}"
