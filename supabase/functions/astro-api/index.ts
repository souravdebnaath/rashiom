const freeAstroBaseUrl = "https://api.freeastroapi.com/api/v2";

const allowedEndpoints = new Set([
  "vedic/chart",
  "vedic/panchang",
  "vedic/compatibility",
]);

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
};

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  const url = new URL(request.url);
  const pathParts = url.pathname
    .split("/")
    .filter(Boolean)
    .filter((part) => part !== "astro-api");

  if (request.method === "GET" && pathParts[0] === "health") {
    return json({ ok: true, service: "rashiom-supabase-astro-api" });
  }

  if (request.method !== "POST" || pathParts.length !== 2) {
    return json({ error: "Unsupported request." }, 404);
  }

  const endpoint = `${pathParts[0]}/${pathParts[1]}`;
  if (!allowedEndpoints.has(endpoint)) {
    return json({ error: "Unsupported astrology endpoint." }, 404);
  }

  const apiKey = Deno.env.get("FREE_ASTRO_API_KEY");
  if (!apiKey) {
    return json({ error: "FREE_ASTRO_API_KEY is not configured." }, 500);
  }

  let payload: unknown;
  try {
    payload = await request.json();
  } catch (_) {
    payload = {};
  }

  try {
    const upstreamResponse = await fetch(`${freeAstroBaseUrl}/${endpoint}`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "x-api-key": apiKey,
      },
      body: JSON.stringify(sanitizePayload(payload)),
    });

    const text = await upstreamResponse.text();
    let data: unknown;
    try {
      data = JSON.parse(text);
    } catch (_) {
      return json({ error: "Invalid astrology API response." }, 502);
    }

    if (!upstreamResponse.ok) {
      return json(
        { error: "Astrology API request failed.", details: data },
        upstreamResponse.status,
      );
    }

    return json(data);
  } catch (_) {
    return json({ error: "Astrology proxy failed." }, 500);
  }
});

function sanitizePayload(value: unknown): Record<string, unknown> {
  if (!value || typeof value !== "object" || Array.isArray(value)) {
    return {};
  }
  return JSON.parse(JSON.stringify(value));
}

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}
