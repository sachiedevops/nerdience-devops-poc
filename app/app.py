import logging
import os
from flask import Flask, jsonify

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
app = Flask(__name__)

APP_MESSAGE = os.getenv("APP_MESSAGE", "Welcome to Nerdience DevOps PoC!")
API_KEY_SET = bool(os.getenv("API_KEY"))

@app.route("/")
def main():
    app.logger.info("Root endpoint hit")
    return f"{APP_MESSAGE} (secret_configured={API_KEY_SET})\n"

@app.route("/how-are-you")
def hello():
    app.logger.info("How-are-you endpoint hit")
    return "I am good, how about you?\n"

@app.route("/health")
def health():
    return jsonify(status="ok"), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
