from ... import db


class OrderItem(db.Model):
    """Стикувальна таблиця M:M між orders і product (з кількістю)."""
    __tablename__ = "order_item"
    order_id = db.Column(db.Integer, db.ForeignKey("orders.id", ondelete="CASCADE"), primary_key=True)
    product_id = db.Column(db.Integer, db.ForeignKey("product.id"), primary_key=True)
    quantity = db.Column(db.Integer, nullable=False, default=1)

    order = db.relationship("Order", back_populates="items")
    product = db.relationship("Product", back_populates="order_items")

    def to_dto(self):
        return {
            "order_id": self.order_id,
            "product_id": self.product_id,
            "product_name": self.product.name,
            "price": float(self.product.price),
            "quantity": self.quantity,
            "total": float(self.product.price) * self.quantity,
        }
