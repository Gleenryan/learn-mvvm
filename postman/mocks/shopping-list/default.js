const http = require('node:http');
const { setTimeout: delay } = require('node:timers/promises');

const items = new Map();
const port = Number(process.env.PORT ?? 8765);
const allowLAN = process.argv.includes('--lan');
const host = allowLAN ? '::' : '127.0.0.1';

function json(response, status, body) {
  console.log(response.req.method + ' ' + status);
  response.writeHead(status, {
    'Content-Type': 'application/json',
    'Cache-Control': 'no-store'
  });
  response.end(JSON.stringify(body));
}

http.createServer(async (request, response) => {
  try {
    const path = request.url;
    const match = /^\/items\/([a-f\d]{8}(?:-[a-f\d]{4}){3}-[a-f\d]{12})$/i.exec(path);
    const isRead = request.method === 'GET' && path === '/items';
    const isWrite = request.method === 'PUT' && match;

    if (!isRead && !isWrite) {
      return json(response, 404, { message: 'Endpoint not found' });
    }

    await delay(650);
    const scenario = request.headers['x-shopping-scenario'];
    if (scenario === 'offline') {
      return json(response, 503, { message: 'Simulated service outage' });
    }
    if (scenario === 'fail') {
      return json(response, 500, { message: 'Simulated request failure' });
    }

    if (isWrite) {
      let body = '';
      for await (const chunk of request) {
        body += chunk;
        if (body.length > 16384) {
          return json(response, 413, { message: 'Request too large' });
        }
      }
      const item = JSON.parse(body);
      const id = match[1].toUpperCase();
      if (typeof item?.id !== 'string' || item.id.toUpperCase() !== id || typeof item.name !== 'string' ||
          !item.name.trim() || typeof item.isPurchased !== 'boolean') {
        return json(response, 400, { message: 'Invalid shopping item' });
      }
      items.set(id, { id, name: item.name.trim(), isPurchased: item.isPurchased });
    }

    return json(response, 200, [...items.values()]);
  } catch (error) {
    const status = error instanceof SyntaxError ? 400 : 500;
    return json(response, status, { message: 'Could not process request' });
  }
}).listen(port, host, () => {
  const location = allowLAN ? 'on the local network, port ' : 'at http://127.0.0.1:';
  console.log('Shopping list server ' + location + port);
});
