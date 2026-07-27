const http = require('http');
const fs = require('fs');

fs.writeFileSync('server.log', '');

const server = http.createServer((req, res) => {
  const start = Date.now();

  if (req.method === 'GET' && req.url === '/api/users') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify([]));
  } else if (req.method === 'GET' && req.url.startsWith('/api/users/')) {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ id: req.url.split('/')[3] }));
  } else if (req.method === 'GET' && req.url === '/api/error400') {
    res.writeHead(400, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ error: 'Bad request' }));
  } else if (req.method === 'GET' && req.url === '/api/error500') {
    res.writeHead(500, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ error: 'Server error' }));
  } else {
    res.writeHead(404);
    res.end();
  }

  const latency = Date.now() - start;
  const logLine = `${req.method} ${req.url} ${res.statusCode} ${latency}`;
  fs.appendFileSync('server.log', logLine + '\n');
});

server.listen(3000, () => {
  console.log('Server running on http://localhost:3000');
});