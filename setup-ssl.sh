#!/bin/bash

set -e

DOMAIN="paste.metrix.world"
EMAIL="contact@metrix.world"
data_path="./data/certbot"
rsa_key_size=4096

echo "### Step 1: Starting HTTP-only server for challenge validation..."
# First, start with HTTP-only nginx for challenge validation
docker-compose -f docker-compose-ssl.yml down
cat > nginx/temp-nginx.conf << EOF
events {
    worker_connections 1024;
}
http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;
    client_max_body_size 16M;
    
    upstream app {
        server pastebin:5000;
    }
    
    server {
        listen 80;
        server_name $DOMAIN;
        
        location /.well-known/acme-challenge/ {
            root /var/www/certbot;
        }
        
        location / {
            proxy_pass http://app;
            proxy_set_header Host \$host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto \$scheme;
        }
    }
}
EOF

# Start services with HTTP-only config
DOCKER_CONTENT="version: '3.8'
services:
  pastebin:
    build: ./app
    container_name: pastebin_app
    environment:
      - SECRET_KEY=\${SECRET_KEY}
    volumes:
      - uploads_data:/app/uploads
    networks:
      - pastebin_network

  nginx:
    image: nginx:alpine
    container_name: pastebin_nginx
    ports:
      - '80:80'
    volumes:
      - ./nginx/temp-nginx.conf:/etc/nginx/nginx.conf
      - ./data/certbot/conf:/etc/letsencrypt
      - ./data/certbot/www:/var/www/certbot
    depends_on:
      - pastebin
    networks:
      - pastebin_network

volumes:
  uploads_data:

networks:
  pastebin_network:
    driver: bridge"

echo "$DOCKER_CONTENT" > docker-compose-temp.yml

docker-compose -f docker-compose-temp.yml up -d

echo "### Step 2: Requesting SSL certificate..."
mkdir -p "$data_path"

# Get SSL certificate
docker run --rm --name certbot \
    -v "$(pwd)/data/certbot/conf:/etc/letsencrypt" \
    -v "$(pwd)/data/certbot/www:/var/www/certbot" \
    certbot/certbot certonly --webroot -w /var/www/certbot \
    --email $EMAIL \
    -d $DOMAIN \
    --rsa-key-size $rsa_key_size \
    --agree-tos \
    --force-renewal

echo "### Step 3: Switching to SSL configuration..."
docker-compose -f docker-compose-temp.yml down
docker-compose -f docker-compose-ssl.yml up -d

# Clean up temp files
rm nginx/temp-nginx.conf docker-compose-temp.yml

echo "### SSL setup complete! Your site is now available at https://$DOMAIN"