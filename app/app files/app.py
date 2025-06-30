from flask import Flask, request, jsonify
import datetime

app = Flask(__name__)

@app.route('/')
def get_time_and_ip():
    """
    Returns a JSON response with the current timestamp and the visitor's IP address.
    Prioritizes X-Forwarded-For header for IP when behind a proxy/load balancer.
    """
    # Get current UTC timestamp in ISO 8601 format
    current_timestamp = datetime.datetime.now(datetime.timezone.utc).isoformat()

    # Get the client's IP address
    # Check X-Forwarded-For first, as it's common when behind a load balancer (like Azure Application Gateway)
    # If not present, fall back to request.remote_addr
    visitor_ip = request.headers.get('X-Forwarded-For', request.remote_addr)

    # If X-Forwarded-For contains multiple IPs (e.g., "client_ip, proxy_ip, another_proxy_ip"), take the first one, which is typically the client's original IP.
    if ',' in visitor_ip:
        visitor_ip = visitor_ip.split(',')[0].strip()

    response_data = {
        "timestamp": current_timestamp,
        "ip": visitor_ip
    }

    return jsonify(response_data)

if __name__ == '__main__':
    # This block is for local development testing only.
    # For production, Gunicorn (as defined in Dockerfile) will run the app.
    app.run(host='0.0.0.0', port=80, debug=True)
