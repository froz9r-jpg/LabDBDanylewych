from .general_dao import GeneralDAO
from ..domain import Customer, Order


class CustomerDAO(GeneralDAO):
    model = Customer

    def find_orders(self, customer_id):
        return Order.query.filter_by(customer_id=customer_id).all()
