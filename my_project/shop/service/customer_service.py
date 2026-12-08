from ..dao import customer_dao
from ..domain import Customer

FIELDS = ("first_name", "last_name", "email", "city")


class CustomerService:
    def get_all(self):
        return customer_dao.find_all()

    def get_by_id(self, customer_id):
        return customer_dao.find_by_id(customer_id)

    def create(self, data):
        for f in ("first_name", "last_name", "email"):
            if not data.get(f):
                raise ValueError(f"{f} is required")
        if "@" not in data["email"]:
            raise ValueError("invalid email")
        return customer_dao.create(Customer(**{f: data.get(f) for f in FIELDS}))

    def update(self, customer_id, data):
        c = customer_dao.find_by_id(customer_id)
        if c is None:
            return None
        return customer_dao.update(c, {k: v for k, v in data.items() if k in FIELDS})

    def delete(self, customer_id):
        c = customer_dao.find_by_id(customer_id)
        if c is None:
            return False
        if c.orders:
            raise ValueError("customer has orders")
        customer_dao.delete(c)
        return True

    def get_orders(self, customer_id):
        if customer_dao.find_by_id(customer_id) is None:
            return None
        return customer_dao.find_orders(customer_id)
