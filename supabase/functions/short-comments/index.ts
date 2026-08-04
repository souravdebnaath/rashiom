type CommentPayload = {
  action?: "comment" | "like";
  videoId?: number | string;
  authorName?: string;
  body?: string;
  deviceId?: string;
};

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

  try {
    if (request.method === "GET") {
      const url = new URL(request.url);
      const videoId = parseVideoId(url.searchParams.get("video_id"));
      if (videoId == null) return json({ error: "Invalid video_id" }, 400);
      const [comments, likesCount] = await Promise.all([
        readComments(videoId),
        readLikeCount(videoId),
      ]);
      return json({ ok: true, data: comments, likesCount });
    }

    if (request.method !== "POST") {
      return json({ error: "Method not allowed" }, 405);
    }

    const payload = await request.json() as CommentPayload;
    const videoId = parseVideoId(payload.videoId);
    if (videoId == null) {
      return json({ error: "videoId is required" }, 400);
    }

    if (payload.action === "like") {
      const deviceId = cleanText(payload.deviceId, 120);
      if (!deviceId) return json({ error: "deviceId is required" }, 400);
      await insertLike({ videoId, deviceId });
      const likesCount = await readLikeCount(videoId);
      return json({ ok: true, likesCount });
    }

    const authorName = cleanText(payload.authorName, 80) || "RashiOm User";
    const body = cleanText(payload.body, 500);
    if (!body) {
      return json({ error: "body is required" }, 400);
    }

    const comment = await insertComment({ videoId, authorName, body });
    return json({ ok: true, data: comment });
  } catch (error) {
    console.error("short-comments failed", error);
    const message = error instanceof Error ? error.message : "Comment service failed";
    return json({ error: message }, 500);
  }
});

async function readComments(videoId: number) {
  const url = new URL(`${requireEnv("SUPABASE_URL")}/rest/v1/short_video_comments`);
  url.searchParams.set("video_id", `eq.${videoId}`);
  url.searchParams.set("select", "id,video_id,author_name,body,created_at");
  url.searchParams.set("order", "created_at.desc");
  url.searchParams.set("limit", "50");

  const response = await fetch(url, {
    headers: serviceHeaders(),
  });
  if (!response.ok) {
    throw new Error(`Read comments failed: ${response.status} ${await response.text()}`);
  }
  return response.json();
}

async function readLikeCount(videoId: number) {
  const url = new URL(`${requireEnv("SUPABASE_URL")}/rest/v1/short_video_likes`);
  url.searchParams.set("video_id", `eq.${videoId}`);
  url.searchParams.set("select", "id");

  const response = await fetch(url, {
    headers: {
      ...serviceHeaders(),
      "Prefer": "count=exact",
    },
  });
  if (!response.ok) {
    throw new Error(`Read likes failed: ${response.status} ${await response.text()}`);
  }
  const range = response.headers.get("content-range");
  if (range) {
    const total = range.split("/").pop();
    const parsed = Number(total);
    if (Number.isFinite(parsed)) return parsed;
  }
  const rows = await response.json();
  return Array.isArray(rows) ? rows.length : 0;
}

async function insertLike(input: { videoId: number; deviceId: string }) {
  const response = await fetch(`${requireEnv("SUPABASE_URL")}/rest/v1/short_video_likes`, {
    method: "POST",
    headers: {
      ...serviceHeaders(),
      "Content-Type": "application/json",
      "Prefer": "resolution=ignore-duplicates,return=minimal",
    },
    body: JSON.stringify({
      video_id: input.videoId,
      device_id: input.deviceId,
    }),
  });
  if (!response.ok && response.status !== 409) {
    throw new Error(`Insert like failed: ${response.status} ${await response.text()}`);
  }
}

async function insertComment(input: {
  videoId: number;
  authorName: string;
  body: string;
}) {
  const response = await fetch(`${requireEnv("SUPABASE_URL")}/rest/v1/short_video_comments`, {
    method: "POST",
    headers: {
      ...serviceHeaders(),
      "Content-Type": "application/json",
      "Prefer": "return=representation",
    },
    body: JSON.stringify({
      video_id: input.videoId,
      author_name: input.authorName,
      body: input.body,
    }),
  });
  if (!response.ok) {
    throw new Error(`Insert comment failed: ${response.status} ${await response.text()}`);
  }
  const rows = await response.json();
  return Array.isArray(rows) ? rows[0] : rows;
}

function parseVideoId(value: unknown) {
  const parsed = Number(value);
  return Number.isFinite(parsed) && parsed > 0 ? Math.floor(parsed) : null;
}

function cleanText(value: unknown, maxLength: number) {
  const text = String(value ?? "").trim().replace(/\s+/g, " ");
  return text ? text.slice(0, maxLength) : "";
}

function serviceHeaders() {
  const serviceRoleKey = requireEnv("SUPABASE_SERVICE_ROLE_KEY");
  return {
    "Authorization": `Bearer ${serviceRoleKey}`,
    "apikey": serviceRoleKey,
  };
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
