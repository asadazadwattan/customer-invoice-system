-- ==============================================================================
-- PortFlow 3D Pro - Full Relational Database Schema
-- Includes Customer Advance Wallets, Container Cost/Profit, Attachments, Audit Log
-- ==============================================================================

CREATE TABLE IF NOT EXISTS customers (
    id SERIAL PRIMARY KEY,
    customer_code VARCHAR(30) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    company_name VARCHAR(255),
    phone VARCHAR(50),
    email VARCHAR(150),
    address TEXT,
    wallet_balances JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS containers (
    id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
    container_number VARCHAR(30) NOT NULL,
    size_type VARCHAR(20) DEFAULT '40HC',
    cleared_delivery_date DATE,
    paid_by_currency JSONB DEFAULT '{}',
    attachments JSONB DEFAULT '[]',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS container_charges (
    id SERIAL PRIMARY KEY,
    container_id INT NOT NULL REFERENCES containers(id) ON DELETE CASCADE,
    charge_label VARCHAR(150) NOT NULL,
    currency VARCHAR(10) NOT NULL CHECK (currency IN ('PKR', 'AED', 'USD', 'SAR', 'AFN', 'TOMAN', 'GBP', 'EURO')),
    amount NUMERIC(14, 2) NOT NULL DEFAULT 0,
    cost_amount NUMERIC(14, 2) NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS single_container_invoices (
    id SERIAL PRIMARY KEY,
    invoice_number VARCHAR(50) UNIQUE NOT NULL,
    container_id INT NOT NULL REFERENCES containers(id) ON DELETE CASCADE,
    customer_id INT NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
    issued_date DATE NOT NULL,
    qr_payload TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS payments (
    id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
    container_id INT REFERENCES containers(id) ON DELETE SET NULL,
    currency VARCHAR(10) NOT NULL CHECK (currency IN ('PKR', 'AED', 'USD', 'SAR', 'AFN', 'TOMAN', 'GBP', 'EURO')),
    amount NUMERIC(14, 2) NOT NULL,
    payment_date DATE NOT NULL,
    reference_note VARCHAR(150),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS staff_users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('ADMIN', 'BILLING', 'VIEWER')),
    pin_code VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS audit_log (
    id SERIAL PRIMARY KEY,
    user_label VARCHAR(150) NOT NULL,
    device_id VARCHAR(50) NOT NULL,
    action_description TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS settings (
    setting_key VARCHAR(100) PRIMARY KEY,
    setting_value JSONB NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_containers_customer ON containers(customer_id);
CREATE INDEX IF NOT EXISTS idx_charges_container ON container_charges(container_id);
CREATE INDEX IF NOT EXISTS idx_payments_customer ON payments(customer_id);
CREATE INDEX IF NOT EXISTS idx_audit_created ON audit_log(created_at DESC);
