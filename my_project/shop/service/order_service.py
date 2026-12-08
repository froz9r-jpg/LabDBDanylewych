from ..dao import order_dao, customer_dao, product_dao
from ..domain import Order

STATUSES = ("new", "paid", "shipped", "done", "cancelled")


class OrderService:
    def get_all(self):
        return order_dao.find_all()

    def get_by_id(self, order_id):
        return order_dao.find_by_id(order_id)

    def create(self, data):
        if customer_dao.find_by_id(data.get("customer_id")) is None:
            raise ValueError("customer not found")
        return order_dao.create(Order(customer_id=data["customer_id"]))

    def update(self, order_id, data):
        order = order_dao.find_by_id(order_id)
        if order is None:
            return None
        if data.get("status") not in STATUSES:
            raise ValueError(f"status must be one of {STATUSES}")
        return order_dao.update(order, {"status": data["status"]})

    def delete(self, order_id):
        order = order_dao.find_by_id(order_id)
        if order is None:
            return False
        order_dao.delete(order)
        return True

    # ---- M:M order <-> product ----
    def get_items(self, order_id):
        if order_dao.find_by_id(order_id) is None:
            return None
        return order_dao.find_items(order_id)

    def add_item(self, order_id, data):
        order = order_dao.find_by_id(order_id)
        product = product_dao.find_by_id(data.get("product_id"))
        if order is None or product is None:
            return None
        qty = int(data.get("quantity", 1))
        if qty <= 0:
            raise ValueError("quantity must be > 0")
        if order.status != "new":
            raise ValueError("only new orders can be changed")
        if product.stock < qty:
            raise ValueError("not enough stock")
        return order_dao.add_item(order_id, product.id, qty)

    def remove_item(self, order_id, product_id):
        item = order_dao.find_item(order_id, product_id)
        if item is None:
            return False
        order_dao.remove_item(item)
        return True

    def total(self, order_id):
        items = order_dao.find_items(order_id)
        return sum(float(i.product.price) * i.quantity for i in items)
