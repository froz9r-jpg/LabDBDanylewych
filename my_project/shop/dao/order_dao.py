from ... import db
from .general_dao import GeneralDAO
from ..domain import Order, OrderItem


class OrderDAO(GeneralDAO):
    model = Order

    def find_items(self, order_id):
        """M:M: усі товари замовлення."""
        return OrderItem.query.filter_by(order_id=order_id).all()

    def find_item(self, order_id, product_id):
        return db.session.get(OrderItem, (order_id, product_id))

    def add_item(self, order_id, product_id, quantity):
        item = self.find_item(order_id, product_id)
        if item:
            item.quantity += quantity
        else:
            item = OrderItem(order_id=order_id, product_id=product_id, quantity=quantity)
            db.session.add(item)
        db.session.commit()
        return item

    def remove_item(self, item):
        db.session.delete(item)
        db.session.commit()
