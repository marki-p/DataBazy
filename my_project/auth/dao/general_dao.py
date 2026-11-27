from my_project.utils.db import db

class GeneralDAO:
    def __init__(self, model):
        self.model = model

    def find_all(self):
        return self.model.query.all()

    def find_by_id(self, entity_id):
        return db.session.get(self.model, entity_id)

    def create(self, entity):
        db.session.add(entity)
        db.session.commit()
        return entity

    def update(self, entity_id, data):
        entity = self.find_by_id(entity_id)
        if not entity:
            return None
        pk_cols = [c.name for c in self.model.__table__.primary_key.columns]
        for key, value in data.items():
            if hasattr(entity, key) and key not in pk_cols:
                setattr(entity, key, value)
        db.session.commit()
        return entity

    def delete(self, entity_id):
        entity = self.find_by_id(entity_id)
        if not entity:
            return False
        db.session.delete(entity)
        db.session.commit()
        return True
