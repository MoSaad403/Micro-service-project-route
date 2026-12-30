#!/bin/sh
set -eu

if ! command -v openssl >/dev/null 2>&1; then
    echo "Error: openssl is required."
    exit 1
fi

SECRET_DIR=".secrets"

mkdir -p "$SECRET_DIR"
chmod 700 "$SECRET_DIR"

generate_secret() {
    name="$1"
    length="$2"
    file="$SECRET_DIR/$name"

    if [ -f "$file" ]; then
        echo "Keeping existing secret: $name"
    else
        openssl rand -hex "$length" > "$file"
        chmod 600 "$file"
        echo "Generated: $name"
    fi
}

generate_secret db_password 32
generate_secret redis_password 32
generate_secret jwt_secret 64
generate_secret internal_token 32
generate_secret admin_password 24

echo "All secrets are ready in $SECRET_DIR/"
