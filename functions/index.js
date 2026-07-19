'use strict';

const crypto = require('crypto');
const cors = require('cors');
const express = require('express');
const admin = require('firebase-admin');
const {onRequest} = require('firebase-functions/v2/https');

admin.initializeApp();

const app = express();
const db = admin.firestore();
const freeAstroBaseUrl = 'https://api.freeastroapi.com/api/v2';
const allowedEndpoints = new Set([
  'vedic/chart',
  'vedic/panchang',
  'vedic/compatibility',
]);

app.use(cors({origin: true}));
app.use(express.json({limit: '64kb'}));

app.get('/health', (_request, response) => {
  response.json({ok: true, service: 'rashiom-astro-api'});
});

app.post('/:group/:method', async (request, response) => {
  const endpoint = `${request.params.group}/${request.params.method}`;
  if (!allowedEndpoints.has(endpoint)) {
    response.status(404).json({error: 'Unsupported astrology endpoint.'});
    return;
  }

  const apiKey = process.env.FREE_ASTRO_API_KEY;
  if (!apiKey) {
    response.status(500).json({error: 'FREE_ASTRO_API_KEY is not configured.'});
    return;
  }

  try {
    const payload = sanitizePayload(request.body);
    const cacheKey = cacheKeyFor(endpoint, payload);
    const cached = await readCache(cacheKey);
    if (cached) {
      response.set('x-rashiom-cache', 'hit');
      response.json(cached);
      return;
    }

    const upstreamResponse = await fetch(`${freeAstroBaseUrl}/${endpoint}`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': apiKey,
      },
      body: JSON.stringify(payload),
    });
    const text = await upstreamResponse.text();
    let data;
    try {
      data = JSON.parse(text);
    } catch (error) {
      response.status(502).json({error: 'Invalid astrology API response.'});
      return;
    }

    if (!upstreamResponse.ok) {
      response.status(upstreamResponse.status).json({
        error: 'Astrology API request failed.',
        details: data,
      });
      return;
    }

    await writeCache(cacheKey, data, ttlMsFor(endpoint));
    response.set('x-rashiom-cache', 'miss');
    response.json(data);
  } catch (error) {
    response.status(500).json({error: 'Astrology proxy failed.'});
  }
});

exports.api = onRequest(
  {
    region: 'asia-south1',
    timeoutSeconds: 30,
    memory: '256MiB',
    secrets: ['FREE_ASTRO_API_KEY'],
  },
  app,
);

function sanitizePayload(value) {
  if (!value || typeof value !== 'object' || Array.isArray(value)) {
    return {};
  }
  return JSON.parse(JSON.stringify(value));
}

function cacheKeyFor(endpoint, payload) {
  const stablePayload = JSON.stringify(sortKeys(payload));
  const hash = crypto.createHash('sha256').update(stablePayload).digest('hex');
  return `${endpoint.replace('/', '_')}_${hash}`;
}

function sortKeys(value) {
  if (Array.isArray(value)) return value.map(sortKeys);
  if (!value || typeof value !== 'object') return value;
  return Object.keys(value)
    .sort()
    .reduce((accumulator, key) => {
      accumulator[key] = sortKeys(value[key]);
      return accumulator;
    }, {});
}

function ttlMsFor(endpoint) {
  if (endpoint === 'vedic/panchang') return 24 * 60 * 60 * 1000;
  if (endpoint === 'vedic/chart') return 365 * 24 * 60 * 60 * 1000;
  return 30 * 24 * 60 * 60 * 1000;
}

async function readCache(cacheKey) {
  if (process.env.FUNCTIONS_EMULATOR === 'true') return null;
  try {
    const snapshot = await db.collection('astroApiCache').doc(cacheKey).get();
    if (!snapshot.exists) return null;
    const cached = snapshot.data();
    if (!cached || cached.expiresAt.toMillis() <= Date.now()) return null;
    return cached.data;
  } catch (error) {
    return null;
  }
}

async function writeCache(cacheKey, data, ttlMs) {
  if (process.env.FUNCTIONS_EMULATOR === 'true') return;
  try {
    await db.collection('astroApiCache').doc(cacheKey).set({
      data,
      expiresAt: admin.firestore.Timestamp.fromMillis(Date.now() + ttlMs),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  } catch (error) {
    // Cache is an optimization; never fail a live astrology response because of it.
  }
}
