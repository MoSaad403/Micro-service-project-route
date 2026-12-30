#!/bin/sh
set -eu

SECRET_DIR="/run/secrets"
SERVICE="$1"
shift

read_secret() {
    cat "$SECRET_DIR/$1"
}

case "$SERVICE" in
    gateway)
        export REDIS_URL="redis://:$(read_secret redis_password)@redis:6379"
        export JWT_SECRET="$(read_secret jwt_secret)"
        export INTERNAL_TOKEN="$(read_secret internal_token)"
        ;;

    user-service)
        export DATABASE_URL="postgres://app:$(read_secret db_password)@postgres:5432/users_db"
        export REDIS_URL="redis://:$(read_secret redis_password)@redis:6379"
        export JWT_SECRET="$(read_secret jwt_secret)"
        export INTERNAL_TOKEN="$(read_secret internal_token)"
	export ADMIN_PASSWORD="$(read_secret admin_password)"
        ;;

    product-service)
        export INTERNAL_TOKEN="$(read_secret internal_token)"
	export DATABASE_URL="postgres://app:$(read_secret db_password)@postgres:5432/products_db"
        export REDIS_URL="redis://:$(read_secret redis_password)@redis:6379"
        ;;

    order-service)
        export INTERNAL_TOKEN="$(read_secret internal_token)"
	export DATABASE_URL="postgres://app:$(read_secret db_password)@postgres:5432/orders_db"
        export REDIS_URL="redis://:$(read_secret redis_password)@redis:6379"
        export INTERNAL_TOKEN="$(read_secret internal_token)"
        ;;

    notification-service)
        export INTERNAL_TOKEN="$(read_secret internal_token)"
	export DATABASE_URL="postgres://app:$(read_secret db_password)@postgres:5432/notifications_db"
        export REDIS_URL="redis://:$(read_secret redis_password)@redis:6379"
        ;;

    *)
        echo "Unknown service: $SERVICE" >&2
        exit 1
        ;;
esac

exec "$@"
