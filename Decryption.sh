#!/bin/bash

# Extract package:
tar -xf package.tar

# Unwrap the keys:
openssl pkeyutl \
  -decrypt \
  -inkey private.pem \
  -pkeyopt rsa_padding_mode:oaep \
  -pkeyopt rsa_oaep_md:sha256 \
  -in keys.wrapped \
  -out keys.bin || exit 1

# Read keys:
K=$(sed -n '1p' keys.bin)
MK=$(sed -n '2p' keys.bin)

# Extract IV:
head -c 16 iv_cipher.bin > iv.bin

# Convert IV to hex:
IV=$(xxd -p iv.bin | tr -d '\n')

# Extract ciphertext:
tail -c +17 iv_cipher.bin > ciphertext.bin

# Recompute HMAC:
openssl dgst -sha256 \
  -mac HMAC \
  -macopt hexkey:$MK \
  -binary \
  iv_cipher.bin > tag_check.bin

# Verify HMAC:
python3 -c "import hmac,sys
a=open('tag.bin','rb').read()
b=open('tag_check.bin','rb').read()

if not hmac.compare_digest(a,b):
    print('ERROR HMAC verification failed')
    sys.exit(1)" || exit 1

# Only if verification succeeds:
openssl enc -d -aes-256-cbc \
  -K "$K" \
  -iv "$IV" \
  -in ciphertext.bin \
  -out recovered.txt