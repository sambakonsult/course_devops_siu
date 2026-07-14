FROM dhi.io/postgres:latest

# Copy the secret password file
COPY secret_password /tmp/secret_password

# Set the POSTGRES_PASSWORD environment variable from the secret file
ENV POSTGRES_PASSWORD_FILE=/tmp/secret_password
