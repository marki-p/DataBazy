class GeneralService:
    def __init__(self, dao):
        self.dao = dao

    def find_all(self):
        items = self.dao.find_all()
        return [item.to_dto() for item in items]

    def find_by_id(self, entity_id):
        item = self.dao.find_by_id(entity_id)
        return item.to_dto() if item else None

    def create(self, data):
        entity = self.dao.model(**data)
        created = self.dao.create(entity)
        return created.to_dto()

    def update(self, entity_id, data):
        updated = self.dao.update(entity_id, data)
        return updated.to_dto() if updated else None

    def delete(self, entity_id):
        return self.dao.delete(entity_id)
