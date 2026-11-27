from flask import jsonify, request

class GeneralController:
    def __init__(self, service):
        self.service = service

    def find_all(self):
        dtos = self.service.find_all()
        return jsonify(dtos), 200

    def find_by_id(self, entity_id):
        dto = self.service.find_by_id(entity_id)
        if dto is None:
            return jsonify({"error": "Resource not found"}), 404
        return jsonify(dto), 200

    def create(self):
        data = request.get_json() or {}
        try:
            dto = self.service.create(data)
            return jsonify(dto), 201
        except Exception as e:
            return jsonify({"error": str(e)}), 400

    def update(self, entity_id):
        data = request.get_json() or {}
        try:
            dto = self.service.update(entity_id, data)
            if dto is None:
                return jsonify({"error": "Resource not found"}), 404
            return jsonify(dto), 200
        except Exception as e:
            return jsonify({"error": str(e)}), 400

    def delete(self, entity_id):
        try:
            success = self.service.delete(entity_id)
            if not success:
                return jsonify({"error": "Resource not found"}), 404
            return jsonify({"message": "Resource deleted successfully"}), 200
        except Exception as e:
            return jsonify({"error": str(e)}), 400
