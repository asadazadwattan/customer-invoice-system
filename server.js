// ==============================================================================
// PortFlow 3D Pro - Node.js Server & Multicurrency Profit/Balance API
// ==============================================================================

const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = process.env.PORT || 3000;
const HTML_FILE = path.join(__dirname, 'index.html');
const CURRENCIES = ['PKR', 'AED', 'USD', 'SAR', 'AFN', 'TOMAN', 'GBP', 'EURO'];

function summarizeMulticurrencyBalances(customers, containers) {
  const globalRemaining = {};
  const globalProfit = {};
  CURRENCIES.forEach(cur => { globalRemaining[cur] = 0; globalProfit[cur] = 0; });

  const perCustomer = customers.map(cust => {
    const remaining = {}, profit = {};
    CURRENCIES.forEach(cur => { remaining[cur] = 0; profit[cur] = 0; });

    const custConts = containers.filter(c => c.customerId === cust.id);
    custConts.forEach(c => {
      const billed = {}, cost = {};
      CURRENCIES.forEach(cur => { billed[cur] = 0; cost[cur] = 0; });

      (c.charges || []).forEach(ch => {
        const cur = CURRENCIES.includes(ch.currency) ? ch.currency : 'USD';
        billed[cur] += Number(ch.amount) || 0;
        cost[cur] += Number(ch.cost) || 0;
      });

      const paidMap = c.paidByCurrency || {};
      CURRENCIES.forEach(cur => {
        const rem = Math.max(0, billed[cur] - (Number(paidMap[cur]) || 0));
        const prof = billed[cur] - cost[cur];
        remaining[cur] += rem;
        profit[cur] += prof;
        globalRemaining[cur] += rem;
        globalProfit[cur] += prof;
      });
    });

    return { customerId: cust.id, name: cust.name, containerCount: custConts.length, remaining, profit };
  });

  return { globalRemaining, globalProfit, perCustomer };
}

const server = http.createServer((req, res) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') { res.writeHead(204); res.end(); return; }

  if (req.url === '/api/health' && req.method === 'GET') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ ok: true, currencies: CURRENCIES }));
    return;
  }

  if (req.url === '/api/balances' && req.method === 'POST') {
    let body = '';
    req.on('data', chunk => { body += chunk; });
    req.on('end', () => {
      try {
        const payload = JSON.parse(body || '{}');
        const summary = summarizeMulticurrencyBalances(payload.customers || [], payload.containers || []);
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ success: true, data: summary }));
      } catch (err) {
        res.writeHead(400, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ success: false, error: err.message }));
      }
    });
    return;
  }

  if (req.url === '/' || req.url === '/index.html') {
    fs.readFile(HTML_FILE, (err, data) => {
      if (err) { res.writeHead(500, { 'Content-Type': 'text/plain' }); res.end('Error: ' + err.message); return; }
      res.writeHead(200, { 'Content-Type': 'text/html' });
      res.end(data);
    });
    return;
  }

  res.writeHead(404, { 'Content-Type': 'text/plain' });
  res.end('Not Found');
});

server.listen(PORT, () => {
  console.log(`PortFlow 3D Pro running at http://localhost:${PORT}`);
});
