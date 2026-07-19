type AnalyticsEvent = {
  occurred_at: string;
  event_date: string;
  event_name: string;
  install_id_hash?: string;
  platform?: string;
  campaign?: string;
  campaign_id?: string;
  language?: string;
  country?: string;
  active_hour?: number;
  ad_format?: string;
  placement?: string;
};

type SendStat = {
  occurred_at: string;
  event_date: string;
  campaign: string;
  campaign_id: string;
  language: string;
  topic: string;
  sent_count: number;
  failed_count: number;
};

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, x-rashiom-dashboard-secret, x-rashiom-dashboard-phone, x-rashiom-dashboard-password",
  "Access-Control-Allow-Methods": "GET, OPTIONS",
};

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "GET") {
    return json({ error: "Method not allowed" }, 405);
  }

  if (!isAuthorized(request)) {
    return json({ error: "Unauthorized" }, 401);
  }

  const url = new URL(request.url);
  const live = await readLiveSummary();
  if (url.searchParams.get("live") === "1") {
    return json({ live });
  }
  const end = normalizeDate(url.searchParams.get("end")) ??
    new Date().toISOString().slice(0, 10);
  const start = normalizeDate(url.searchParams.get("start")) ?? end;

  const [events, sends] = await Promise.all([
    readRows<AnalyticsEvent>("analytics_events", start, end),
    readRows<SendStat>("notification_send_stats", start, end),
  ]);

  return json({
    start,
    end,
    live,
    rows: buildRows(events, sends),
  });
});

async function readLiveSummary() {
  const nowWindowMinutes = 3;
  const historyWindowMinutes = 30;
  const nowCutoff = new Date(Date.now() - nowWindowMinutes * 60 * 1000);
  const since = new Date(Date.now() - historyWindowMinutes * 60 * 1000);
  const query = new URLSearchParams({
    select: "occurred_at,install_id_hash,language,country,platform",
    occurred_at: `gte.${since.toISOString()}`,
    order: "occurred_at.desc",
    limit: "10000",
  });
  const response = await fetch(
    `${requireEnv("SUPABASE_URL")}/rest/v1/analytics_events?${query}`,
    {
      headers: {
        "Authorization": `Bearer ${requireEnv("SUPABASE_SERVICE_ROLE_KEY")}`,
        "apikey": requireEnv("SUPABASE_SERVICE_ROLE_KEY"),
      },
    },
  );
  if (!response.ok) {
    throw new Error(`live analytics read failed: ${response.status} ${await response.text()}`);
  }
  const events = await response.json() as AnalyticsEvent[];
  const activeLast30Minutes = new Set(
    events.map((event) => event.install_id_hash).filter(Boolean),
  );
  const onlineNow = new Set(
    events
      .filter((event) =>
        new Date(event.occurred_at).getTime() >= nowCutoff.getTime()
      )
      .map((event) => event.install_id_hash)
      .filter(Boolean),
  );
  return {
    onlineUsers: onlineNow.size,
    onlineNow: onlineNow.size,
    activeLast30Minutes: activeLast30Minutes.size,
    nowWindowMinutes,
    historyWindowMinutes,
    lastActivityAt: events[0]?.occurred_at ?? null,
    syncedAt: new Date().toISOString(),
  };
}

function isAuthorized(request: Request) {
  const expectedPhone = Deno.env.get("RASHIOM_DASHBOARD_PHONE") ?? "";
  const expectedPassword = Deno.env.get("RASHIOM_DASHBOARD_PASSWORD") ?? "";
  const suppliedPhone = request.headers.get("x-rashiom-dashboard-phone") ?? "";
  const suppliedPassword =
    request.headers.get("x-rashiom-dashboard-password") ?? "";

  if (
    expectedPhone &&
    expectedPassword &&
    suppliedPhone === expectedPhone &&
    suppliedPassword === expectedPassword
  ) {
    return true;
  }

  const expectedSecret = Deno.env.get("RASHIOM_ANALYTICS_DASHBOARD_SECRET") ??
    Deno.env.get("RASHIOM_DAILY_PUSH_SECRET") ?? "";
  const suppliedSecret = request.headers.get("x-rashiom-dashboard-secret") ??
    "";
  return Boolean(expectedSecret && suppliedSecret === expectedSecret);
}

function buildRows(events: AnalyticsEvent[], sends: SendStat[]) {
  const rowMap = new Map<string, Record<string, unknown>>();

  for (const send of sends) {
    const key = rowKey({
      date: send.event_date,
      campaign: send.campaign,
      language: send.language,
      country: "",
      platform: "android",
      activeHour: hour(send.occurred_at),
    });
    const row = ensureRow(rowMap, key, {
      date: send.event_date,
      campaign: send.campaign,
      language: send.language,
      country: "",
      platform: "android",
      activeHour: hour(send.occurred_at),
    });
    row.sent = Number(row.sent ?? 0) + Number(send.sent_count ?? 0);
    row.failed = Number(row.failed ?? 0) + Number(send.failed_count ?? 0);
  }

  const usersByRow = new Map<string, Set<string>>();
  const repeatUsersByRow = new Map<string, Set<string>>();
  const firstDateByInstall = new Map<string, string>();
  for (const event of [...events].sort((a, b) =>
    a.event_date.localeCompare(b.event_date)
  )) {
    if (event.install_id_hash && !firstDateByInstall.has(event.install_id_hash)) {
      firstDateByInstall.set(event.install_id_hash, event.event_date);
    }
  }

  for (const event of events) {
    const campaign = event.campaign ?? "app";
    const language = event.language ?? "";
    const country = event.country ?? "";
    const platform = event.platform ?? "android";
    const activeHour = event.active_hour ?? hour(event.occurred_at);
    const key = rowKey({
      date: event.event_date,
      campaign,
      language,
      country,
      platform,
      activeHour,
    });
    const row = ensureRow(rowMap, key, {
      date: event.event_date,
      campaign,
      language,
      country,
      platform,
      activeHour,
    });

    if (event.event_name === "notification_received") {
      row.delivered = Number(row.delivered ?? 0) + 1;
    } else if (event.event_name === "notification_foreground_impression") {
      row.impressions = Number(row.impressions ?? 0) + 1;
    } else if (event.event_name === "notification_open") {
      row.opens = Number(row.opens ?? 0) + 1;
    } else if (event.event_name === "ad_request") {
      row.adRequests = Number(row.adRequests ?? 0) + 1;
    } else if (event.event_name === "ad_loaded") {
      row.adLoaded = Number(row.adLoaded ?? 0) + 1;
    } else if (event.event_name === "ad_impression") {
      row.adImpressions = Number(row.adImpressions ?? 0) + 1;
    } else if (event.event_name === "ad_failed") {
      row.adFailed = Number(row.adFailed ?? 0) + 1;
    }

    if (event.install_id_hash) {
      const userSet = usersByRow.get(key) ?? new Set<string>();
      userSet.add(event.install_id_hash);
      usersByRow.set(key, userSet);
      if (firstDateByInstall.get(event.install_id_hash) !== event.event_date) {
        const repeatSet = repeatUsersByRow.get(key) ?? new Set<string>();
        repeatSet.add(event.install_id_hash);
        repeatUsersByRow.set(key, repeatSet);
      }
    }
    row.sessions = Number(row.sessions ?? 0) +
      (event.event_name === "session_start" ? 1 : 0);
  }

  for (const [key, row] of rowMap) {
    const users = usersByRow.get(key)?.size ?? 0;
    const repeatUsers = repeatUsersByRow.get(key)?.size ?? 0;
    row.users = users;
    row.repeatUsers = repeatUsers;
    row.newUsers = Math.max(users - repeatUsers, 0);
  }

  return [...rowMap.values()].sort((a, b) =>
    String(a.date).localeCompare(String(b.date))
  );
}

function ensureRow(
  rowMap: Map<string, Record<string, unknown>>,
  key: string,
  base: Record<string, unknown>,
) {
  const existing = rowMap.get(key);
  if (existing) return existing;
  const row = {
    ...base,
    sent: 0,
    failed: 0,
    delivered: 0,
    impressions: 0,
    opens: 0,
    users: 0,
    newUsers: 0,
    repeatUsers: 0,
    sessions: 0,
    adRequests: 0,
    adLoaded: 0,
    adFailed: 0,
    adImpressions: 0,
  };
  rowMap.set(key, row);
  return row;
}

async function readRows<T>(table: string, start: string, end: string) {
  const query = new URLSearchParams({
    select: "*",
    event_date: `gte.${start}`,
    order: "occurred_at.asc",
    limit: "50000",
  });
  query.append("event_date", `lte.${end}`);
  const response = await fetch(
    `${requireEnv("SUPABASE_URL")}/rest/v1/${table}?${query}`,
    {
      headers: {
        "Authorization": `Bearer ${requireEnv("SUPABASE_SERVICE_ROLE_KEY")}`,
        "apikey": requireEnv("SUPABASE_SERVICE_ROLE_KEY"),
      },
    },
  );
  if (!response.ok) {
    throw new Error(`${table} read failed: ${response.status} ${await response.text()}`);
  }
  return await response.json() as T[];
}

function rowKey(parts: {
  date: string;
  campaign: string;
  language: string;
  country: string;
  platform: string;
  activeHour: number;
}) {
  return [
    parts.date,
    parts.campaign,
    parts.language,
    parts.country,
    parts.platform,
    parts.activeHour,
  ].join("|");
}

function hour(value: string) {
  return new Date(value).getHours();
}

function normalizeDate(value: string | null) {
  if (!value || !/^\d{4}-\d{2}-\d{2}$/.test(value)) return null;
  return value;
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
