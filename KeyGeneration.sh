#!/bin/bash

# Generate RSA-2048 private key protected by a passphrase:
openssl genpkey \
  -algorithm RSA \
  -pkeyopt rsa_keygen_bits:2048 \
  -aes-256-cbc \
  -out private.pem

# Lock down permissions:
chmod 600 private.pem

# Extract the public key: (It requires the passphrase)
openssl pkey \
  -in private.pem \
  -pubout \
  -out public.pem