import unittest
from backend.models import UserRole, User

class TestModels(unittest.TestCase):
    def test_user_creation(self):
        user = User(
            user_id="u123",
            name="John Doe",
            email="john@example.com",
            role=UserRole.HOMEOWNER
        )
        self.assertEqual(user.user_id, "u123")
        self.assertEqual(user.name, "John Doe")
        self.assertEqual(user.role, "homeowner")

if __name__ == '__main__':
    unittest.main()
