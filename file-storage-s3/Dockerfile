FROM adobe/s3mock

# Install Git and debugging tools
RUN apt-get update && \
    apt-get install -y git telnet net-tools && \
    rm -rf /var/lib/apt/lists/*

# Expose the ports
EXPOSE 9090 9191
