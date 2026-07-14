FROM node:18-alpine

# Set the working directory
WORKDIR /app

# Copy the application source code
COPY . /app

# Expose the dev server port
EXPOSE 3000

# Start the Nuxt dev server
CMD ["npx", "nuxi", "dev", "--host", "0.0.0.0"]
