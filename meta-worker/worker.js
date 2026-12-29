const GRAPH_VERSION = "v27.0";
const ALLOWED_ORIGIN = "https://natchapoljaikla-rgb.github.io";

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "content-type": "application/json; charset=utf-8",
      "access-control-allow-origin": ALLOWED_ORIGIN,
      "access-control-allow-methods": "GET, OPTIONS",
      "access-control-allow-headers": "content-type",
      "cache-control": "no-store"
    }
  });
}

async function graph(path, token) {
  const url = new URL(`https://graph.facebook.com/${GRAPH_VERSION}/${path}`);
  url.searchParams.set("access_token", token);
  const response = await fetch(url.toString());
  const body = await response.json();
  if (!response.ok || body.error) {
    const error = body.error || {};
    throw new Error(error.message || "Meta Graph API request failed");
  }
  return body;
}

export default {
  async fetch(request, env) {
    if (request.method === "OPTIONS") {
      return new Response(null, {
        headers: {
          "access-control-allow-origin": ALLOWED_ORIGIN,
          "access-control-allow-methods": "GET, OPTIONS",
          "access-control-allow-headers": "content-type",
          "access-control-max-age": "86400"
        }
      });
    }

    const url = new URL(request.url);
    if (url.pathname === "/health") return json({ ok: true, service: "TL LAUNDRY Meta import API" });

    if (request.method !== "GET") return json({ error: "Method not allowed" }, 405);
    if (!env.META_PAGE_ID || !env.META_PAGE_ACCESS_TOKEN) {
      return json({ error: "Meta integration is not configured on the server." }, 503);
    }

    try {
      if (url.pathname === "/api/albums") {
        const result = await graph(
          `${env.META_PAGE_ID}/albums?fields=id,name,description,created_time,cover_photo&limit=100`,
          env.META_PAGE_ACCESS_TOKEN
        );
        return json({ data: result.data || [], paging: result.paging || null });
      }

      const match = url.pathname.match(/^\/api\/albums\/([0-9]+)\/photos$/);
      if (match) {
        const albumId = match[1];
        const result = await graph(
          `${albumId}/photos?fields=id,name,images,link,created_time,width,height&limit=100`,
          env.META_PAGE_ACCESS_TOKEN
        );
        return json({ data: result.data || [], paging: result.paging || null });
      }

      return json({ error: "Not found" }, 404);
    } catch (error) {
      return json({ error: error.message || "Unable to read Facebook Page data" }, 502);
    }
  }
};
