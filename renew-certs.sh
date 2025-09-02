#!/bin/bash

echo "### Renewing SSL certificates ..."
docker-compose -f docker-compose-ssl.yml run --rm certbot renew

echo "### Reloading nginx ..."
docker-compose -f docker-compose-ssl.yml exec nginx nginx -s reload

echo "### Certificate renewal completed!"