# Simple Pastebin

A simple pastebin service that supports both text and image uploads (PNG, JPG, GIF) with Docker and nginx reverse proxy.

## Features

- Upload and share text content
- Upload and share images (PNG, JPG, JPEG, GIF)
- Clean web interface
- Direct file links for sharing
- Docker containerized with nginx reverse proxy
- Compatible with screenshot uploading programs like xshare

## Quick Start

### Basic HTTP Setup
1. Clone/download this project
2. Run with Docker Compose:

```bash
docker-compose up -d
```

3. Access the pastebin at `http://localhost`

### SSL/HTTPS Setup with Let's Encrypt

1. **Configure your domain**:
   - Edit `.env` file and set your domain and email:
   ```bash
   DOMAIN=your-domain.com
   EMAIL=your-email@example.com
   SECRET_KEY=your-random-secret-key
   ```

2. **Make sure your domain points to your server** (DNS A record)

3. **Initialize SSL certificates**:
   ```bash
   ./init-letsencrypt.sh
   ```

4. **Your pastebin will be available at** `https://your-domain.com`

### Certificate Renewal
Certificates auto-renew every 12 hours via the certbot container. You can also manually renew:
```bash
./renew-certs.sh
```

## Usage

### Web Interface
- Visit `http://localhost` to access the upload interface
- Paste text or upload files
- Get shareable links for your uploads

### API Usage
Upload files via POST to `/upload`:

```bash
# Upload text
curl -X POST -F "text=Hello World" http://localhost/upload

# Upload file
curl -X POST -F "file=@image.png" http://localhost/upload
```

## Configuration

- Maximum file size: 16MB
- Supported formats: TXT, PNG, JPG, JPEG, GIF
- Files are stored persistently in Docker volume

## Architecture

- **Flask App**: Handles uploads and serves content
- **Nginx**: Reverse proxy for the Flask application
- **Docker**: Containerized deployment
- **Persistent Storage**: Uploads stored in Docker volume