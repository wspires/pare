"""540 tests, 3 of which fail on purpose: the noisy run that
assets/demo.gif summarizes. Not part of the repository's test suite."""
import logging, pytest
from shop import cart

SKUS = sorted(cart.PRICES)

@pytest.mark.parametrize("sku", SKUS)
def test_price_positive(sku):
    assert cart.price(sku) > 0

@pytest.mark.parametrize("n", range(1, 120))
def test_total_scales(n):
    assert cart.total([("sku-0001", n)]) == round(cart.price("sku-0001") * n, 2)

@pytest.mark.parametrize("zone", ["us", "eu", "apac"])
@pytest.mark.parametrize("kg", [0.5, 1, 2, 5, 10, 20])
def test_ship_quote(zone, kg):
    assert cart.ship_quote(kg, zone) > 0

def test_coupon_percent():
    assert cart.total([("sku-0010", 2)], coupon="SAVE10") == 8.28

def test_ship_quote_latam():
    assert cart.ship_quote(1, "latam") > 0

def test_total_rounding():
    logging.getLogger("shop.cart").warning("rounding mode is half-even")
    assert cart.total([("sku-0002", 3)]) == 5.23
