from flask import Flask, jsonify
import os
app = Flask(__name__)

@app.route('/')
def index():
    return jsonify(service="service-a", message="Hello from service A!")

@app.route('/who')
def who():
    return jsonify(service="service-a", pod=os.getenv('HOSTNAME', 'unknown'))

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8080)
