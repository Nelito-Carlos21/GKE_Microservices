from flask import Flask, jsonify
import os
app = Flask(__name__)

@app.route('/')
def index():
    return jsonify(service="service-b", message="Hello from service B!")

@app.route('/who')
def who():
    return jsonify(service="service-b", pod=os.getenv('HOSTNAME', 'unknown'))

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8081)
