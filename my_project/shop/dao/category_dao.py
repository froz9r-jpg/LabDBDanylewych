from .general_dao import GeneralDAO
from ..domain import Category, Product


class CategoryDAO(GeneralDAO):
    model = Category

    def find_products(self, category_id):
        return Product.query.filter_by(category_id=category_id).all()
