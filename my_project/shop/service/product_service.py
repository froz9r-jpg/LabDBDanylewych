from ..dao import product_dao, category_dao
from ..domain import Product

FIELDS = ("name", "price", "stock", "category_id")


class ProductService:
    def get_all(self):
        return product_dao.find_all()

    def get_by_id(self, product_id):
        return product_dao.find_by_id(product_id)

    def _validate(self, data):
        if "price" in data and float(data["price"]) < 0:
            raise ValueError("price must be >= 0")
        if "stock" in data and int(data["stock"]) < 0:
            raise ValueError("stock must be >= 0")
        if "category_id" in data and category_dao.find_by_id(data["category_id"]) is None:
            raise ValueError("category not found")

    def create(self, data):
        for f in ("name", "price", "category_id"):
            if data.get(f) in (None, ""):
                raise ValueError(f"{f} is required")
        data.setdefault("stock", 0)
        self._validate(data)
        return product_dao.create(Product(**{f: data[f] for f in FIELDS}))

    def update(self, product_id, data):
        product = product_dao.find_by_id(product_id)
        if product is None:
            return None
        upd = {k: v for k, v in data.items() if k in FIELDS}
        self._validate(upd)
        return product_dao.update(product, upd)

    def delete(self, product_id):
        product = product_dao.find_by_id(product_id)
        if product is None:
            return False
        if product.order_items:
            raise ValueError("product is used in orders")
        product_dao.delete(product)
        return True

    def get_orders(self, product_id):
        if product_dao.find_by_id(product_id) is None:
            return None
        return product_dao.find_orders(product_id)
