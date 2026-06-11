from flask import Flask, request, jsonify
from flask_cors import CORS
import pickle
import pandas as pd
import os

app = Flask(__name__)
CORS(app)  # allows Flutter web (localhost) to call this API

# ── Load model ────────────────────────────────────────────────────────────
# Place ev_range_prediction_model.pkl in the SAME folder as this server.py
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
MODEL_PATH = os.path.join(BASE_DIR, 'ev_range_prediction_model.pkl')

with open(MODEL_PATH, 'rb') as f:
    model = pickle.load(f)

print(f"✅ Model loaded from {MODEL_PATH}")
print(f"   Type: {type(model)}")

# ── Exact values from the dataset ─────────────────────────────────────────
VALID_MODELS    = ['Nexon EV', 'Tiago EV', 'ZS EV', 'XUV400', 'Atto 3']
VALID_ROAD_TYPES = ['City', 'Highway', 'Hill']


@app.route('/predict', methods=['POST'])
def predict():
    try:
        data = request.get_json()

        # ── Validate required fields ──────────────────────────────────────
        required = ['model_name', 'battery_percentage', 'current_speed',
                    'odometer_km', 'road_type']
        for field in required:
            if field not in data:
                return jsonify({'error': f'Missing field: {field}'}), 400

        model_name         = data['model_name']
        battery_percentage = float(data['battery_percentage'])
        current_speed      = float(data['current_speed'])
        odometer_km        = float(data['odometer_km'])
        road_type          = data['road_type']

        # ── Validate categorical values ───────────────────────────────────
        if model_name not in VALID_MODELS:
            return jsonify({'error': f'Invalid model_name. Must be one of: {VALID_MODELS}'}), 400
        if road_type not in VALID_ROAD_TYPES:
            return jsonify({'error': f'Invalid road_type. Must be one of: {VALID_ROAD_TYPES}'}), 400
        if not (0 <= battery_percentage <= 100):
            return jsonify({'error': 'battery_percentage must be between 0 and 100'}), 400

        # ── Build input DataFrame with exact column names from training ───
        input_df = pd.DataFrame([{
            'Model_Name':         model_name,
            'Battery_Percentage': battery_percentage,
            'Current_Speed':      current_speed,
            'Odometer_km':        odometer_km,
            'Road_Type':          road_type,
        }])

        # ── Predict ───────────────────────────────────────────────────────
        predicted_range = model.predict(input_df)[0]
        predicted_range = round(float(predicted_range), 2)

        return jsonify({
            'predicted_range_km': predicted_range,
            'inputs': {
                'model_name':         model_name,
                'battery_percentage': battery_percentage,
                'current_speed':      current_speed,
                'odometer_km':        odometer_km,
                'road_type':          road_type,
            }
        })

    except ValueError as e:
        return jsonify({'error': f'Invalid number format: {str(e)}'}), 400
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/health', methods=['GET'])
def health():
    return jsonify({'status': 'ok', 'model': str(type(model).__name__)})


if __name__ == '__main__':
    print("🚀 EV Range Prediction API running at http://localhost:8000")
    print("   POST /predict  — get range prediction")
    print("   GET  /health   — check server status")
    app.run(host='0.0.0.0', port=8000, debug=True)