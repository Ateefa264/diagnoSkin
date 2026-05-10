/// <reference path="./agora-shim.d.ts" />
import "jsr:@supabase/functions-js/edge-runtime.d.ts"
import { RtcTokenBuilder, RtcRole } from "npm:agora-token@2.0.5"

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
}

function parseUid(raw: unknown): string | number {
  if (raw === undefined || raw === null) return 0
  if (typeof raw === "number" && Number.isFinite(raw)) return raw
  if (typeof raw === "string" && raw.trim() !== "") {
    const n = Number(raw)
    if (Number.isFinite(n)) return n
  }
  return 0
}

async function handler(req: Request): Promise<Response> {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders })
  }

  try {
    let body: Record<string, unknown> = {}
    try {
      body = await req.json() as Record<string, unknown>
    } catch {
      body = {}
    }

    const channelName =
      typeof body.channelName === "string" ? body.channelName : ""

    if (!channelName) {
      return new Response(
        JSON.stringify({ error: "channelName is required" }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      )
    }

    const appId = Deno.env.get("AGORA_APP_ID")
    const appCertificate = Deno.env.get("AGORA_APP_CERTIFICATE")

    if (!appId || !appCertificate) {
      console.error("Missing Agora App ID or Certificate")
      return new Response(
        JSON.stringify({ error: "Agora credentials not configured" }),
        {
          status: 500,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      )
    }

    const uid = parseUid(body.uid)
    const role = RtcRole.PUBLISHER
    // agora-token expects seconds from now for both tokenExpire and privilegeExpire (not Unix timestamps).
    const expireSeconds = 3600

    const token = RtcTokenBuilder.buildTokenWithUid(
      appId,
      appCertificate,
      channelName,
      uid,
      role,
      expireSeconds,
      expireSeconds,
    )

    return new Response(JSON.stringify({ token }), {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    })
  } catch (error: unknown) {
    const message = error instanceof Error ? error.message : String(error)
    return new Response(JSON.stringify({ error: message }), {
      status: 400,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    })
  }
}

addEventListener("fetch", (event: Event) => {
  const fetchEvent = event as unknown as {
    request: Request
    respondWith: (response: Promise<Response> | Response) => void
  }
  fetchEvent.respondWith(handler(fetchEvent.request))
})
