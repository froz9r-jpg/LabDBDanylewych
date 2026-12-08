from ..dao import category_dao
from ..domain import Category


class CategoryService:
    def get_all(self):
        return category_dao.find_all()

    def get_by_id(self, category_id):
        return category_dao.find_by_id(category_id)

    def create(self, data):
        name = (data.get("name") or "").strip()
        if not name:
            raise ValueError("name is required")
        return category_dao.create(Category(name=name))

    def update(self, category_id, data):
        cat = category_dao.find_by_id(category_id)
        if cat is None:
            return None
        if "name" in data and not str(data["name"]).strip():
            raise ValueError("name must not be empty")
        return category_dao.update(cat, {k: v for k, v in data.items() if k == "name"})

    def delete(self, category_id):
        cat = category_dao.find_by_id(category_id)
        if cat is None:
            return False
        if cat.products:
            raise ValueError("category has products; remove them first")
        category_dao.delete(cat)
        return True

    def get_products(self, category_id):
        if category_dao.find_by_id(category_id) is None:
            return None
        return category_dao.find_products(category_id)
