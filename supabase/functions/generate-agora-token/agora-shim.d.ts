/** Ambient types for editors using TypeScript (Deno resolves `npm:` at build time). */
declare module "npm:agora-token@2.0.5" {
  export namespace RtcRole {
    const PUBLISHER: number
    const SUBSCRIBER: number
  }
  export namespace RtcTokenBuilder {
    function buildTokenWithUid(
      appId: string,
      appCertificate: string,
      channelName: string,
      uid: string | number,
      role: number,
      tokenExpire: number,
      privilegeExpire: number,
    ): string
  }
}

declare const Deno: {
  env: {
    get(key: string): string | undefined
  }
}
