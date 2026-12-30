#!/bin/sh
set -eu

SECRET_DIR="/run/secrets"
SERVICE="$1"
shift

read_secret() {
    file="$SECRET_DIR/$1"

    if [ ! -r "$file" ]; then
        echo "Error: secret is not readable: $file" >&2
        return 1
    fi

    value="$(cat "$file")" || return 1

    if [ -z "$value" ]; then
        echo "Error: secret is empty: $file" >&2
        return 1
    fi

    printf '%s' "$value"
}

case "$SERVICE" in
    gateway)
        REDIS_PASSWORD="$(read_secret redis_password)"
        JWT_SECRET_VALUE="$(read_secret jwt_secret)"
        INTERNAL_TOKEN_VALUE="$(read_secret internal_token)"

        export REDIS_URL="redis://:${REDIS_PASSWORD}@redis:6379"
        export JWT_SECRET="$JWT_SECRET_VALUE"
        export INTERNAL_TOKEN="$INTERNAL_TOKEN_VALUE"
        ;;

    user-service)
        DB_PASSWORD="$(read_secret db_password)"
        REDIS_PASSWORD="$(read_secret redis_password)"
        JWT_SECRET_VALUE="$(read_secret jwt_secret)"
        INTERNAL_TOKEN_VALUE="$(read_secret internal_token)"
        ADMIN_PASSWORD="$(read_secret admin_password)"

        export DATABASE_URL="postgres://app:${DB_PASSWORD}@postgres:5432/users_db"
        export REDIS_URL="redis://:${REDIS_PASSWORD}@redis:6379"
        export JWT_SECRET="$JWT_SECRET_VALUE"
        export INTERNAL_TOKEN="$INTERNAL_TOKEN_VALUE"
        export ADMIN_PASSWORD
        ;;

    product-service)
        DB_PASSWORD="$(read_secret db_password)"
        REDIS_PASSWORD="$(read_secret redis_password)"
        INTERNAL_TOKEN_VALUE="$(read_secret internal_token)"

        export DATABASE_URL="postgres://app:${DB_PASSWORD}@postgres:5432/products_db"
        export REDIS_URL="redis://:${REDIS_PASSWORD}@redis:6379"
        export INTERNAL_TOKEN="$INTERNAL_TOKEN_VALUE"
        ;;

    order-service)
        DB_PASSWORD="$(read_secret db_password)"
        REDIS_PASSWORD="$(read_secret redis_password)"
        INTERNAL_TOKEN_VALUE="$(read_secret internal_token)"

        export DATABASE_URL="postgres://app:${DB_PASSWORD}@postgres:5432/orders_db"
        export REDIS_URL="redis://:${REDIS_PASSWORD}@redis:6379"
        export INTERNAL_TOKEN="$INTERNAL_TOKEN_VALUE"
        ;;

    notification-service)
        DB_PASSWORD="$(read_secret db_password)"
        REDIS_PASSWORD="$(read_secret redis_password)"
        INTERNAL_TOKEN_VALUE="$(read_secret internal_token)"

        export DATABASE_URL="postgres://app:${DB_PASSWORD}@postgres:5432/notifications_db"
        export REDIS_URL="redis://:${REDIS_PASSWORD}@redis:6379"
        export INTERNAL_TOKEN="$INTERNAL_TOKEN_VALUE"
        ;;

    *)
        echo "Unknown service: $SERVICE" >&2
        exit 1
        ;;
esac

exec "$@"
