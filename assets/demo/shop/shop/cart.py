"""A toy cart for the README demo. Three bugs are left in on purpose
(see tests/test_cart.py); do not fix them."""
import json, logging, warnings
log = logging.getLogger("shop.cart")

PRICES = {f"sku-{i:04d}": round(1 + i * 0.37, 2) for i in range(400)}

def price(sku):
    log.info("price lookup %s", sku)
    return PRICES[sku]

def total(items, coupon=None):
    t = sum(price(s) * q for s, q in items)
    if coupon:
        t -= apply_coupon(t, coupon)
    return round(t, 2)

def apply_coupon(t, code):
    warnings.warn("apply_coupon(code=...) is deprecated; pass a Coupon", DeprecationWarning)
    rules = json.loads(code)          # codes used to be JSON
    return t * rules["pct"] / 100

def ship_quote(weight_kg, zone):
    rates = {"us": 4.0, "eu": 6.5, "apac": 9.0}
    log.debug("quote %s %s", weight_kg, zone)
    return round(rates[zone] + 1.2 * weight_kg, 2)
