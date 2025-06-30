# Use a Python Alpine base image for a very lightweight build
# Alpine Linux is known for its small footprint.
FROM python:3.12-alpine3.20

# Upgrade system packages to patch vulnerabilities and remove cache
RUN apk update && apk upgrade --no-cache

# Set the working directory inside the container
WORKDIR /app

# Copy the requirements file and install dependencies
# Using --no-cache-dir to keep the image small by not storing pip's cache
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Running as a non-root user
RUN adduser -D appuser
USER appuser

# Copy the application code into the container
COPY app.py .

# Expose the port that the Gunicorn server will listen on
# This port needs to be exposed in your Kubernetes Service/Ingress later
EXPOSE 8080

# Run the application using Gunicorn: -b 0.0.0.0:8080 binds to all interfaces, app:app refers to the Flask instance in app.py
CMD ["gunicorn", "-b", "0.0.0.0:8080", "app:app"]