const freeAstroBaseUrl = "https://api.freeastroapi.com/api/v2";
const freeAstroV1BaseUrl = "https://api.freeastroapi.com/api/v1";

const allowedEndpoints = new Set([
  "vedic/chart",
  "vedic/panchang",
  "vedic/compatibility",
]);

const rawImageEndpoints = new Set(["vedic/visual/chart"]);
const rawSvgEndpoints = new Set(["natal/chart"]);

const allowedGetEndpoints = new Set(["horoscope/daily/sign"]);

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
  const pathParts = endpointPathParts(url);

  if (request.method === "GET" && pathParts[0] === "health") {
    return json({ ok: true, service: "rashiom-supabase-astro-api" });
  }

  if (request.method === "GET" && pathParts.length === 3) {
    const endpoint = `${pathParts[0]}/${pathParts[1]}/${pathParts[2]}`;
    if (!allowedGetEndpoints.has(endpoint)) {
      return json({ error: "Unsupported astrology endpoint." }, 404);
    }
    return proxyGet(endpoint, url);
  }

  if (
    request.method !== "POST" ||
    (pathParts.length !== 2 && pathParts.length !== 3)
  ) {
    return json({ error: "Unsupported request." }, 404);
  }

  const endpoint = pathParts.join("/");
  if (
    !allowedEndpoints.has(endpoint) &&
    !rawImageEndpoints.has(endpoint) &&
    !rawSvgEndpoints.has(endpoint)
  ) {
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
    const upstreamBase = rawSvgEndpoints.has(endpoint)
      ? freeAstroV1BaseUrl
      : freeAstroBaseUrl;
    const upstreamPath = endpoint === "natal/chart"
      ? "natal/chart/"
      : endpoint;
    const upstreamResponse = await fetch(`${upstreamBase}/${upstreamPath}`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "x-api-key": apiKey,
      },
      body: JSON.stringify(sanitizePayload(payload)),
    });

    if (rawImageEndpoints.has(endpoint) || rawSvgEndpoints.has(endpoint)) {
      if (!upstreamResponse.ok) {
        const errorText = await upstreamResponse.text();
        return json(
          { error: "Astrology API request failed.", details: errorText },
          upstreamResponse.status,
        );
      }

      if (rawSvgEndpoints.has(endpoint)) {
        return new Response(await upstreamResponse.text(), {
          status: upstreamResponse.status,
          headers: {
            ...corsHeaders,
            "Content-Type": "image/svg+xml",
            "Cache-Control": "public, max-age=86400",
          },
        });
      }

      const contentType =
        upstreamResponse.headers.get("content-type") ??
        "application/octet-stream";
      return new Response(await upstreamResponse.arrayBuffer(), {
        status: upstreamResponse.status,
        headers: {
          ...corsHeaders,
          "Content-Type": contentType,
          "Cache-Control": "public, max-age=86400",
        },
      });
    }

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

async function proxyGet(endpoint: string, url: URL): Promise<Response> {
  const apiKey = Deno.env.get("FREE_ASTRO_API_KEY");
  if (!apiKey) {
    return json({ error: "FREE_ASTRO_API_KEY is not configured." }, 500);
  }

  const upstreamUrl = new URL(`${freeAstroBaseUrl}/${endpoint}`);
  for (const [key, value] of url.searchParams.entries()) {
    upstreamUrl.searchParams.set(key, value);
  }

  try {
    const upstreamResponse = await fetch(upstreamUrl, {
      method: "GET",
      headers: {
        "Content-Type": "application/json",
        "x-api-key": apiKey,
      },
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
}

function endpointPathParts(url: URL): string[] {
  const ignored = new Set(["astro-api", "functions", "v1"]);
  return url.pathname
    .split("/")
    .filter(Boolean)
    .filter((part) => !ignored.has(part));
}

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
