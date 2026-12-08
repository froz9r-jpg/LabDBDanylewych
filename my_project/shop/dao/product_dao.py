from .general_dao import GeneralDAO
from ..domain import Product, OrderItem, Order


class ProductDAO(GeneralDAO):
    model = Product

    def find_orders(self, product_id):
        """M:M: усі замовлення, що містять товар."""
        return (Order.query.join(OrderItem, OrderItem.order_id == Order.id)
                .filter(OrderItem.product_id == product_id).all())
