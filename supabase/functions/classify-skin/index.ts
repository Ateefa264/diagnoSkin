const HF_URL = "https://ateefahafeez-diagnoskin.hf.space/predict"

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, content-type",
}

async function handler(req: Request): Promise<Response> {
  if (req.method === "OPTIONS") {
    return new Response(null, { headers: corsHeaders })
  }

  try {
    const formData = await req.formData()
    const fileField = formData.get("file")

    if (!(fileField instanceof File)) {
      return new Response(
        JSON.stringify({ error: "No image file provided" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      )
    }

    const hfForm = new FormData()
    hfForm.append("file", fileField)

    const hfResponse = await fetch(HF_URL, {
      method: "POST",
      body: hfForm,
    })

    if (!hfResponse.ok) {
      const errText = await hfResponse.text()
      throw new Error(`HuggingFace error ${hfResponse.status}: ${errText}`)
    }

    const result = await hfResponse.json()

    return new Response(
      JSON.stringify(result),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    )

  } catch (error: unknown) {
    const message = error instanceof Error ? error.message : String(error)
    return new Response(
      JSON.stringify({ error: message }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    )
  }
}

addEventListener("fetch", (event: Event) => {
  const fetchEvent = event as unknown as { request: Request; respondWith: (response: Promise<Response> | Response) => void }
  fetchEvent.respondWith(handler(fetchEvent.request))
})