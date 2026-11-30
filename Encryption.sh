#!/bin/bash

# Generate random keys:
K=$(openssl rand -hex 32)
IV=$(openssl rand -hex 16)
MK=$(openssl rand -hex 32)

# Encrypt file:
openssl enc -aes-256-cbc \
  -K "$K" \
  -iv "$IV" \
  -in test.txt \
  -out ciphertext.bin

# Create IV+ciphertext blob:
(
echo -n "$IV" | xxd -r -p
cat ciphertext.bin
) > iv_cipher.bin

# Generate HMAC:
openssl dgst -sha256 \
  -mac HMAC \
  -macopt hexkey:$MK \
  -binary \
  iv_cipher.bin > tag.bin

# Create file containing AES key and HMAC key:
printf "%s\n%s\n" "$K" "$MK" > keys.bin

# Wrap the keys with recipient's RSA public key:
openssl pkeyutl \
  -encrypt \
  -pubin \
  -inkey public.pem \
  -pkeyopt rsa_padding_mode:oaep \
  -pkeyopt rsa_oaep_md:sha256 \
  -in keys.bin \
  -out keys.wrapped

# Create one package:
tar -cf package.tar \
  keys.wrapped \
  tag.bin \
  iv_cipher.bin

# Optional: Cleanup temporary files
rm -f ciphertext.bin keys.bin