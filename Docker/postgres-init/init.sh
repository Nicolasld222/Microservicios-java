#!/bin/bash
set -e

echo "--- Postgres init script: creando bases y tablas si no existen ---"

createdb_if_not_exists() {
  db="$1"
  exists=$(psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" -tAc "SELECT 1 FROM pg_database WHERE datname='$db'")
  if [ "$exists" = "1" ]; then
    echo "Database '$db' already exists"
  else
    echo "Creating database '$db'..."
    psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" -c "CREATE DATABASE \"$db\";"
  fi
}

# Crear las bases
createdb_if_not_exists productdb
createdb_if_not_exists orderdb
createdb_if_not_exists inventorydb

# Crear tablas en productdb
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname=productdb <<'EOSQL'
CREATE TABLE IF NOT EXISTS products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    price NUMERIC(10,2),
    stock INT
);

INSERT INTO products (name, description, price, stock)
  SELECT 'iphone_13', 'Smartphone Apple', 1299.00, 100
  WHERE NOT EXISTS (SELECT 1 FROM products WHERE name='iphone_13');
EOSQL

-- Crear tablas en orderdb
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname=orderdb <<'EOSQL'
CREATE TABLE IF NOT EXISTS orders (
    id SERIAL PRIMARY KEY,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    total NUMERIC(10,2) DEFAULT 0,   -- 👈 aquí agregamos el default
    status VARCHAR(20) DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT now()
);

INSERT INTO orders (product_id, quantity, total, status)
  SELECT 1, 1, 1299.00, 'PENDING'
  WHERE NOT EXISTS (SELECT 1 FROM orders);
EOSQL
# Crear tablas en inventorydb
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname=inventorydb <<'EOSQL'
CREATE TABLE IF NOT EXISTS inventory (
    id SERIAL PRIMARY KEY,
    sku_code VARCHAR(255) NOT NULL,
    quantity INT NOT NULL
);

INSERT INTO inventory (sku_code, quantity)
  SELECT 'iphone_13', 100
  WHERE NOT EXISTS (SELECT 1 FROM inventory WHERE sku_code='iphone_13');
EOSQL

echo "Inicialización de Postgres completada."