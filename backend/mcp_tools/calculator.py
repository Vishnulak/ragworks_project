from typing import Dict, Any, Tuple, List

class CalculatorTool:
    """MCP Tool for expense calculations and validation"""

    # Market rates for validation
    LABOR_RATES = {
        "min": 300,  # ₹ per worker per day
        "max": 1000,
        "avg": 600
    }

    TRANSPORT_RATES = {
        "auto": {"min": 5, "max": 15},  # ₹ per km
        "truck": {"min": 10, "max": 30},
        "tempo": {"min": 8, "max": 20}
    }

    EQUIPMENT_RENTAL = {
        "crane": {"min": 5000, "max": 15000},  # ₹ per day
        "mixer": {"min": 500, "max": 1500},
        "scaffolding": {"min": 1000, "max": 3000}
    }

    def calculate_labor_cost(
        self,
        workers: int,
        days: int,
        wage_per_worker_per_day: float
    ) -> Dict[str, Any]:
        """Calculate labor cost and validate"""

        total = workers * days * wage_per_worker_per_day

        # Check if wage is within reasonable range
        is_valid = self.LABOR_RATES["min"] <= wage_per_worker_per_day <= self.LABOR_RATES["max"]
        deviation = ((wage_per_worker_per_day - self.LABOR_RATES["avg"]) / self.LABOR_RATES["avg"]) * 100

        return {
            "total": total,
            "calculation": f"{workers} workers × {days} days × ₹{wage_per_worker_per_day}/day",
            "is_valid": is_valid,
            "wage_per_worker_per_day": wage_per_worker_per_day,
            "market_avg": self.LABOR_RATES["avg"],
            "deviation_percent": deviation,
            "flags": ["WAGE_ANOMALY"] if not is_valid else []
        }

    def calculate_material_cost(
        self,
        quantity: float,
        unit_price: float,
        unit: str = "unit"
    ) -> Dict[str, Any]:
        """Calculate material cost"""

        total = quantity * unit_price

        return {
            "total": total,
            "calculation": f"{quantity} {unit} × ₹{unit_price}/{unit}",
            "quantity": quantity,
            "unit_price": unit_price,
            "unit": unit
        }

    def calculate_transport_cost(
        self,
        distance: float,
        vehicle_type: str,
        rate_per_km: float
    ) -> Dict[str, Any]:
        """Calculate transport cost and validate"""

        total = distance * rate_per_km

        # Validate against market rates
        market_range = self.TRANSPORT_RATES.get(vehicle_type.lower(), {"min": 5, "max": 50})
        is_valid = market_range["min"] <= rate_per_km <= market_range["max"]

        return {
            "total": total,
            "calculation": f"{distance} km × ₹{rate_per_km}/km ({vehicle_type})",
            "distance": distance,
            "vehicle_type": vehicle_type,
            "rate_per_km": rate_per_km,
            "is_valid": is_valid,
            "market_range": market_range,
            "flags": ["TRANSPORT_ANOMALY"] if not is_valid else []
        }

    def calculate_equipment_rental(
        self,
        equipment_type: str,
        days: int,
        daily_rate: float
    ) -> Dict[str, Any]:
        """Calculate equipment rental cost and validate"""

        total = days * daily_rate

        # Validate against market rates
        market_range = self.EQUIPMENT_RENTAL.get(equipment_type.lower(), {"min": 1000, "max": 10000})
        is_valid = market_range["min"] <= daily_rate <= market_range["max"]

        return {
            "total": total,
            "calculation": f"{days} days × ₹{daily_rate}/day ({equipment_type})",
            "equipment_type": equipment_type,
            "days": days,
            "daily_rate": daily_rate,
            "is_valid": is_valid,
            "market_range": market_range,
            "flags": ["EQUIPMENT_ANOMALY"] if not is_valid else []
        }

    def validate_expense_calculation(
        self,
        expense_type: str,
        submitted_amount: float,
        category_data: Dict[str, Any]
    ) -> Dict[str, Any]:
        """Validate expense calculation based on type"""

        if expense_type == "labor":
            result = self.calculate_labor_cost(
                workers=category_data.get("workers", 1),
                days=category_data.get("days", 1),
                wage_per_worker_per_day=category_data.get("wage", 0)
            )
        elif expense_type == "material":
            result = self.calculate_material_cost(
                quantity=category_data.get("quantity", 1),
                unit_price=category_data.get("unit_price", 0),
                unit=category_data.get("unit", "unit")
            )
        elif expense_type == "transport":
            result = self.calculate_transport_cost(
                distance=category_data.get("distance", 0),
                vehicle_type=category_data.get("vehicle_type", "truck"),
                rate_per_km=category_data.get("rate_per_km", 0)
            )
        elif expense_type == "equipment":
            result = self.calculate_equipment_rental(
                equipment_type=category_data.get("equipment_type", ""),
                days=category_data.get("days", 1),
                daily_rate=category_data.get("daily_rate", 0)
            )
        else:
            return {
                "is_valid": False,
                "error": f"Unknown expense type: {expense_type}",
                "flags": ["INVALID_TYPE"]
            }

        # Compare calculated vs submitted
        calculated = result.get("total", 0)
        difference = abs(calculated - submitted_amount)
        percent_diff = (difference / calculated * 100) if calculated > 0 else 0

        # Allow 5% tolerance for rounding
        calculation_valid = percent_diff <= 5

        flags = result.get("flags", [])
        if not calculation_valid:
            flags.append("CALCULATION_MISMATCH")

        return {
            "is_valid": calculation_valid,
            "calculated_amount": calculated,
            "submitted_amount": submitted_amount,
            "difference": difference,
            "percent_difference": percent_diff,
            "calculation_details": result,
            "flags": flags
        }

    def check_bulk_discount_opportunity(
        self,
        quantity: float,
        unit_price: float,
        item_type: str
    ) -> Dict[str, Any]:
        """Check if bulk discount could apply"""

        # Simple bulk discount thresholds
        bulk_thresholds = {
            "cement": {"threshold": 50, "discount": 0.10},  # 10% off at 50+ bags
            "steel": {"threshold": 100, "discount": 0.15},  # 15% off at 100+ kg
            "brick": {"threshold": 1000, "discount": 0.08},  # 8% off at 1000+ bricks
            "sand": {"threshold": 10, "discount": 0.12},  # 12% off at 10+ units
        }

        threshold_info = bulk_thresholds.get(item_type.lower())

        if not threshold_info:
            return {
                "opportunity": False,
                "reason": "No bulk discount data for this item"
            }

        if quantity >= threshold_info["threshold"]:
            potential_savings = (unit_price * quantity) * threshold_info["discount"]
            return {
                "opportunity": True,
                "threshold": threshold_info["threshold"],
                "discount_percent": threshold_info["discount"] * 100,
                "potential_savings": potential_savings,
                "suggestion": f"Consider bulk purchase of {threshold_info['threshold']}+ units to save ₹{potential_savings:.0f}"
            }

        return {
            "opportunity": False,
            "threshold": threshold_info["threshold"],
            "current_quantity": quantity,
            "needed_for_discount": threshold_info["threshold"] - quantity
        }


# Global instance
calculator_tool = CalculatorTool()
