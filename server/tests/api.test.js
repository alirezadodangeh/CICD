const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const request = require('supertest');
const { version } = require('../package.json');
const app = require('../src/index');

describe('API endpoints', () => {
  it('GET /api/health returns ok with version', async () => {
    const res = await request(app).get('/api/health');
    assert.equal(res.status, 200);
    assert.deepEqual(res.body, { status: 'ok', version });
  });

  it('GET /api/version returns package version', async () => {
    const res = await request(app).get('/api/version');
    assert.equal(res.status, 200);
    assert.deepEqual(res.body, { version });
  });

  it('GET /api/message returns greeting', async () => {
    const res = await request(app).get('/api/message');
    assert.equal(res.status, 200);
    assert.equal(res.body.message, 'سلام از API!');
  });
});
