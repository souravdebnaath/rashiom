type TrackPayload = {
  eventName?: string;
  installId?: string;
  platform?: string;
  occurredAt?: string;
  parameters?: Record<string, unknown>;
};

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, x-rashiom-analytics-client-secret",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return json({ error: "Method not allowed" }, 405);
  }

  const expectedSecret = Deno.env.get("RASHIOM_ANALYTICS_CLIENT_SECRET") ?? "";
  if (expectedSecret) {
    const suppliedSecret =
      request.headers.get("x-rashiom-analytics-client-secret") ?? "";
    if (suppliedSecret !== expectedSecret) {
      return json({ error: "Unauthorized" }, 401);
    }
  }

  let payload: TrackPayload;
  try {
    payload = await request.json();
  } catch (_) {
    return json({ error: "Invalid JSON" }, 400);
  }

  const eventName = normalizeText(payload.eventName);
  if (!eventName || eventName.length > 80) {
    return json({ error: "Invalid eventName" }, 400);
  }

  const parameters = sanitizeParams(payload.parameters ?? {});
  const occurredAt = parseDate(payload.occurredAt) ?? new Date();
  const installIdHash = payload.installId
    ? await sha256(payload.installId)
    : undefined;

  await insertRows("analytics_events", [{
    occurred_at: occurredAt.toISOString(),
    event_name: eventName,
    install_id_hash: installIdHash,
    platform: normalizeText(payload.platform),
    campaign: normalizeText(parameters.campaign),
    campaign_id: normalizeText(parameters.campaign_id),
    language: normalizeText(parameters.language),
    country: normalizeText(parameters.country),
    topic: normalizeText(parameters.topic),
    route: normalizeText(parameters.route),
    ad_format: normalizeText(parameters.ad_format),
    ad_unit_id: normalizeText(parameters.ad_unit_id),
    placement: normalizeText(parameters.placement),
    error_code: normalizeText(parameters.error_code),
    parameters,
  }]);

  return json({ ok: true });
});

async function insertRows(table: string, rows: Record<string, unknown>[]) {
  const response = await fetch(`${requireEnv("SUPABASE_URL")}/rest/v1/${table}`, {
    method: "POST",
    headers: {
      "Authorization": `Bearer ${requireEnv("SUPABASE_SERVICE_ROLE_KEY")}`,
      "Content-Type": "application/json",
      "apikey": requireEnv("SUPABASE_SERVICE_ROLE_KEY"),
      "Prefer": "return=minimal",
    },
    body: JSON.stringify(rows),
  });
  if (!response.ok) {
    throw new Error(`${table} insert failed: ${response.status} ${await response.text()}`);
  }
}

function sanitizeParams(params: Record<string, unknown>) {
  return Object.fromEntries(
    Object.entries(params).slice(0, 40).map(([key, value]) => [
      key.slice(0, 64),
      typeof value === "string" || typeof value === "number" ||
        typeof value === "boolean"
        ? value
        : String(value ?? ""),
    ]),
  );
}

function normalizeText(value: unknown) {
  const text = String(value ?? "").trim();
  return text.length > 0 ? text.slice(0, 240) : undefined;
}

function parseDate(value: unknown) {
  if (!value) return null;
  const date = new Date(String(value));
  return Number.isNaN(date.getTime()) ? null : date;
}

async function sha256(value: string) {
  const bytes = new TextEncoder().encode(value);
  const digest = await crypto.subtle.digest("SHA-256", bytes);
  return Array.from(new Uint8Array(digest))
    .map((byte) => byte.toString(16).padStart(2, "0"))
    .join("");
}

function requireEnv(name: string) {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`Missing ${name}`);
  return value;
}

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
