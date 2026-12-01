# PortFlow Billing - Container Statement & Single Invoice System

Customer container invoicing and statement ledger built for clearing, forwarding, and transport operations.

## Implemented Capabilities

1. **Two Invoice Types**:
   - **Customer Statement**: Per-customer ledger listing all containers, multicurrency totals, paid amounts, and remaining balances.
   - **Single Container Invoice**: Individual invoice generated directly from any container row in a customer's statement.
2. **Interactive Container Inspection**:
   - Clicking any **Container Number** inside a customer statement opens the complete itemized breakdown of charges for that container.
3. **Row Actions**:
   - **Edit**, **Delete**, **Share** (WhatsApp, Email, Clipboard), and **Generate Invoice** on every container.
4. **Multicurrency Dashboard**:
   - Displays all customers' remaining balances broken down across all 8 supported currencies: `PKR`, `AED`, `USD`, `SAR`, `AFN`, `TOMAN`, `GBP`, `EURO`, plus an estimated USD consolidated total.
5. **7 Container Charge Categories**:
   - `Port Storage`, `Demurrage`, `Freight`, `Over Weight Charges`, `DO Charges`, `ITT Charges`, and `Mahsool`.
6. **QR Code & Vector PDF Export**:
   - Embedded pure-JS ISO 18004 QR code rendered on both Customer Statements and Single Container Invoices.
   - Embedded pure-JS Vector PDF 1.4 export (`Download PDF`) plus print-ready A4 styling (`Print`).
7. **Settings & Firebase Configuration**:
   - Full Firebase configuration panel with JSON config parser, Firestore REST connection test, Push/Pull sync, and auto-sync toggle, alongside company profile and FX rate settings.

## Running the App

- **Direct Browser**: Open `index.html` directly in Chrome or Edge.
- **Node.js Server**:
  ```powershell
  cd C:\Users\awmat\.gemini\antigravity\scratch\container-invoice-system
  node server.js
  ```
  Then open `http://localhost:3000`.
