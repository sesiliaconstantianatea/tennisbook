
import "@supabase/functions-js/edge-runtime.d.ts";
import { withSupabase } from "npm:@supabase/server@1";

type ServiceAccount = {
  project_id: string;
  client_email: string;
  private_key: string;
};

function base64Url(value: Uint8Array): string {
  let binary = "";
  for (const byte of value) {
    binary += String.fromCharCode(byte);
  }

  return btoa(binary)
    .replace(/\+/g, "-")
    .replace(/\//g, "_")
    .replace(/=+$/, "");
}

function encodeJson(value: unknown): string {
  return base64Url(
    new TextEncoder().encode(JSON.stringify(value)),
  );
}

async function createAccessToken(
  account: ServiceAccount,
): Promise<string> {
  const now = Math.floor(Date.now() / 1000);

  const header = encodeJson({
    alg: "RS256",
    typ: "JWT",
  });

  const claims = encodeJson({
    iss: account.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    iat: now,
    exp: now + 3600,
  });

  const unsignedToken = `${header}.${claims}`;

  const pem = account.private_key
    .replace(/-----BEGIN PRIVATE KEY-----/g, "")
    .replace(/-----END PRIVATE KEY-----/g, "")
    .replace(/\s/g, "");

  const binary = Uint8Array.from(
    atob(pem),
    (character) => character.charCodeAt(0),
  );

  const privateKey = await crypto.subtle.importKey(
    "pkcs8",
    binary.buffer,
    {
      name: "RSASSA-PKCS1-v1_5",
      hash: "SHA-256",
    },
    false,
    ["sign"],
  );

  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    privateKey,
    new TextEncoder().encode(unsignedToken),
  );

  const jwt = `${unsignedToken}.${base64Url(
    new Uint8Array(signature),
  )}`;

  const response = await fetch(
    "https://oauth2.googleapis.com/token",
    {
      method: "POST",
      headers: {
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body: new URLSearchParams({
        grant_type:
          "urn:ietf:params:oauth:grant-type:jwt-bearer",
        assertion: jwt,
      }),
    },
  );

  const result = await response.json();

  if (!response.ok || !result.access_token) {
    throw new Error("Gagal mendapatkan Firebase access token.");
  }

  return result.access_token;
}

export default {
  fetch: withSupabase(
    { auth: "secret" },
    async (req, ctx) => {
      if (req.method !== "POST") {
        return Response.json(
          { error: "Method not allowed" },
          { status: 405 },
        );
      }

      try {
        const payload = await req.json();
        const notificationId = payload?.record?.id;

        if (!notificationId) {
          return Response.json(
            { error: "Notification ID tidak ditemukan." },
            { status: 400 },
          );
        }

        const { data: notification, error } =
          await ctx.supabaseAdmin
            .from("notifications")
            .select("id,user_id,title,message")
            .eq("id", notificationId)
            .single();

        if (error || !notification) {
          throw new Error("Data notifikasi tidak ditemukan.");
        }

        const { data: devices, error: deviceError } =
          await ctx.supabaseAdmin
            .from("device_tokens")
            .select("token")
            .eq("user_id", notification.user_id);

        if (deviceError) {
          throw new Error("Gagal mengambil perangkat pengguna.");
        }

        if (!devices || devices.length === 0) {
          return Response.json({
            success: true,
            sent: 0,
            message: "Pengguna belum memiliki perangkat terdaftar.",
          });
        }

        const accountJson = Deno.env.get(
          "FIREBASE_SERVICE_ACCOUNT",
        );

        const projectId = Deno.env.get(
          "FIREBASE_PROJECT_ID",
        );

        if (!accountJson || !projectId) {
          throw new Error("Konfigurasi Firebase belum lengkap.");
        }

        const account = JSON.parse(
          accountJson,
        ) as ServiceAccount;

        if (account.project_id !== projectId) {
          throw new Error("Firebase Project ID tidak cocok.");
        }

        const accessToken = await createAccessToken(account);

        let sent = 0;
        let failed = 0;

        for (const device of devices) {
          const response = await fetch(
            `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`,
            {
              method: "POST",
              headers: {
                Authorization: `Bearer ${accessToken}`,
                "Content-Type": "application/json",
              },
              body: JSON.stringify({
                message: {
                  fid: device.token,
                  notification: {
                    title: notification.title,
                    body: notification.message,
                  },
                  data: {
                    notification_id: notification.id,
                  },
                },
              }),
            },
          );

          if (response.ok) {
            sent++;
          } else {
            failed++;
            console.error(
              "FCM gagal mengirim notifikasi:",
              response.status,
              await response.text(),
            );
          }
        }

        return Response.json({
          success: true,
          sent,
          failed,
        });
      } catch (error) {
        console.error("Push notification error:", error);

        return Response.json(
          { error: "Pengiriman notifikasi gagal." },
          { status: 500 },
        );
      }
    },
  ),
};
