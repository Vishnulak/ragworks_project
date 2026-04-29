from typing import Dict, Any, Optional

class MarketTool:
    """MCP Tool for market price checking"""

    # Market price database (simplified)
    MARKET_PRICES = {
        "cement": {"unit": "bag", "price": 450, "range": (400, 500)},
        "steel": {"unit": "kg", "price": 60, "range": (50, 75)},
        "brick": {"unit": "piece", "price": 8, "range": (6, 10)},
        "sand": {"unit": "unit", "price": 1500, "range": (1200, 1800)},
        "gravel": {"unit": "unit", "price": 2000, "range": (1500, 2500)},
        "paint": {"unit": "liter", "price": 400, "range": (300, 500)},
        "tile": {"unit": "sqft", "price": 50, "range": (30, 80)},
        "wood": {"unit": "sqft", "price": 100, "range": (80, 150)},
    }

    LABOR_RATES = {
        "mason": {"rate": 600, "range": (400, 800)},
        "carpenter": {"rate": 700, "range": (500, 900)},
        "electrician": {"rate": 800, "range": (600, 1000)},
        "plumber": {"rate": 750, "range": (550, 950)},
        "laborer": {"rate": 400, "range": (300, 500)},
    }

    def get_market_price(self, item_name: str) -> Optional[Dict[str, Any]]:
        """Get market price for an item"""

        item_lower = item_name.lower()

        # Check materials
        for key, data in self.MARKET_PRICES.items():
            if key in item_lower:
                return {
                    "item": item_name,
                    "type": "material",
                    "market_price": data["price"],
                    "unit": data["unit"],
                    "price_range": data["range"],
                    "source": "Market Database"
                }

        # Check labor
        for key, data in self.LABOR_RATES.items():
            if key in item_lower:
                return {
                    "item": item_name,
                    "type": "labor",
                    "market_price": data["rate"],
                    "unit": "per worker per day",
                    "price_range": data["range"],
                    "source": "Market Database"
                }

        return None

    def check_price_deviation(
        self,
        item_name: str,
        submitted_price: float,
        quantity: int = 1
    ) -> Dict[str, Any]:
        """Check if submitted price deviates from market"""

        market_info = self.get_market_price(item_name)

        if not market_info:
            return {
                "found": False,
                "item": item_name,
                "message": "No market data available"
            }

        market_price = market_info["market_price"]
        min_price, max_price = market_info["price_range"]

        # Calculate deviation
        deviation = ((submitted_price - market_price) / market_price) * 100
        is_within_range = min_price <= submitted_price <= max_price

        flags = []
        if deviation > 20:
            flags.append("PRICE_DEVIATION_HIGH")
        elif deviation > 10:
            flags.append("PRICE_DEVIATION_MEDIUM")

        if not is_within_range:
            flags.append("PRICE_OUT_OF_RANGE")

        return {
            "found": True,
            "item": item_name,
            "submitted_price": submitted_price,
            "market_price": market_price,
            "price_range": market_info["price_range"],
            "deviation_percent": deviation,
            "is_within_range": is_within_range,
            "flags": flags,
            "recommendation": self._get_price_recommendation(deviation, is_within_range)
        }

    def compare_labor_rates(
        self,
        skill_type: str,
        submitted_rate: float
    ) -> Dict[str, Any]:
        """Compare labor rates"""

        skill_lower = skill_type.lower()

        for key, data in self.LABOR_RATES.items():
            if key in skill_lower:
                market_rate = data["rate"]
                min_rate, max_rate = data["range"]

                deviation = ((submitted_rate - market_rate) / market_rate) * 100
                is_within_range = min_rate <= submitted_rate <= max_rate

                flags = []
                if deviation > 20:
                    flags.append("WAGE_ANOMALY")
                elif deviation > 10:
                    flags.append("WAGE_ABOVE_MARKET")

                return {
                    "found": True,
                    "skill": skill_type,
                    "submitted_rate": submitted_rate,
                    "market_rate": market_rate,
                    "rate_range": data["range"],
                    "deviation_percent": deviation,
                    "is_within_range": is_within_range,
                    "flags": flags
                }

        return {
            "found": False,
            "skill": skill_type,
            "message": "No market data for this skill"
        }

    def get_bulk_pricing(
        self,
        item_name: str,
        quantity: int
    ) -> Dict[str, Any]:
        """Get bulk pricing information"""

        market_info = self.get_market_price(item_name)

        if not market_info:
            return {"found": False}

        # Simple bulk discount logic
        base_price = market_info["market_price"]
        discount = 0

        if quantity >= 100:
            discount = 0.15  # 15% off
        elif quantity >= 50:
            discount = 0.10  # 10% off
        elif quantity >= 20:
            discount = 0.05  # 5% off

        bulk_price = base_price * (1 - discount)
        total_savings = (base_price - bulk_price) * quantity

        return {
            "found": True,
            "item": item_name,
            "quantity": quantity,
            "base_price": base_price,
            "bulk_price": bulk_price,
            "discount_percent": discount * 100,
            "total_savings": total_savings,
            "unit": market_info["unit"]
        }

    def _get_price_recommendation(self, deviation: float, is_within_range: bool) -> str:
        """Get recommendation based on price analysis"""

        if is_within_range and abs(deviation) <= 10:
            return "APPROVE"
        elif is_within_range and abs(deviation) <= 20:
            return "NEGOTIATE"
        else:
            return "REJECT"


# Global instance
market_tool = MarketTool()
