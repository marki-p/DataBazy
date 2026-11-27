from datetime import date, datetime, time
from sqlalchemy import Date, DateTime, Time


class GeneralService:
    def __init__(self, dao):
        self.dao = dao

    def _coerce_temporal_fields(self, data):
        """Convert ISO-formatted strings to Python temporal objects for Date/DateTime/Time columns."""
        if not isinstance(data, dict):
            return data
        parsed = dict(data)
        columns = self.dao.model.__table__.columns
        for col in columns:
            if col.name not in parsed:
                continue
            val = parsed[col.name]
            if not isinstance(val, str):
                continue
            if isinstance(col.type, DateTime):
                parsed[col.name] = datetime.fromisoformat(val)
            elif isinstance(col.type, Date):
                parsed[col.name] = date.fromisoformat(val)
            elif isinstance(col.type, Time):
                parsed[col.name] = time.fromisoformat(val)
        return parsed

    def find_all(self):
        items = self.dao.find_all()
        return [item.to_dto() for item in items]

    def find_by_id(self, entity_id):
        item = self.dao.find_by_id(entity_id)
        return item.to_dto() if item else None

    def create(self, data):
        parsed_data = self._coerce_temporal_fields(data)
        entity = self.dao.model(**parsed_data)
        created = self.dao.create(entity)
        return created.to_dto()

    def update(self, entity_id, data):
        parsed_data = self._coerce_temporal_fields(data)
        updated = self.dao.update(entity_id, parsed_data)
        return updated.to_dto() if updated else None

    def delete(self, entity_id):
        return self.dao.delete(entity_id)
