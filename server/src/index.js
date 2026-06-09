const express = require('express');
const { version } = require('../package.json');

const app = express();
const PORT = process.env.PORT || 3000;

app.get('/api/health', (_req, res) => {
  res.json({ status: 'ok', version });
});

app.get('/api/version', (_req, res) => {
  res.json({ version });
});

app.get('/api/message', (_req, res) => {
  res.json({ message: 'سلام از API!' });
});

if (require.main === module) {
  app.listen(PORT, () => {
    console.log(`API listening on port ${PORT}`);
  });
}

module.exports = app;
