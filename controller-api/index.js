const http = require('http');
const server = http.createServer((req, res) => {
  res.writeHead(200);
  res.end('Controller API running');
});
server.listen(process.env.PORT || 8080);
