from ... import db


class GeneralDAO:
    model = None

    def find_all(self):
        return self.model.query.all()

    def find_by_id(self, obj_id):
        return db.session.get(self.model, obj_id)

    def create(self, obj):
        db.session.add(obj)
        db.session.commit()
        return obj

    def update(self, obj, data: dict):
        for key, value in data.items():
            setattr(obj, key, value)
        db.session.commit()
        return obj

    def delete(self, obj):
        db.session.delete(obj)
        db.session.commit()
