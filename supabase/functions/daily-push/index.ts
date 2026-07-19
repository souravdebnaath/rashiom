const firebaseTokenUrl = "https://oauth2.googleapis.com/token";
const fcmScope = "https://www.googleapis.com/auth/firebase.messaging";

const notificationLanguages = [
  "en",
  "hi",
  "bn",
  "mr",
  "gu",
  "ta",
  "te",
  "kn",
  "ml",
  "pa",
  "or",
] as const;

type LanguageCode = (typeof notificationLanguages)[number];
type CampaignKey = "morning" | "focus" | "luckyTime" | "evening" | "night";
type NotificationCopy = Record<LanguageCode, { title: string; body: string }>;

const notificationCampaigns: Record<
  CampaignKey,
  { image: string; imageUrl: string; copy: NotificationCopy }
> = {
  morning: {
    image: "rashiom-morning.png",
    imageUrl:
      "https://i.ibb.co/6JbLD3Yc/call-NQd-Mpco94tlfpj-Fj-PNswz-Zmt.png",
    copy: {
      en: {
        title: "Your rashi is ready",
        body:
          "Check today's guidance: what to do, what to avoid, and your lucky cue.",
      },
      hi: {
        title: "आज का राशिफल तैयार है",
        body: "क्या करें, क्या न करें और आज का शुभ संकेत देखें।",
      },
      bn: {
        title: "আজকের রাশি প্রস্তুত",
        body: "আজ কী করবেন, কী এড়াবেন আর শুভ ইঙ্গিত দেখে নিন।",
      },
      mr: {
        title: "आजचे राशीभविष्य तयार",
        body: "काय करावे, काय टाळावे आणि आजचा शुभ संकेत पाहा.",
      },
      gu: {
        title: "આજનું રાશિફળ તૈયાર છે",
        body: "શું કરવું, શું ટાળવું અને આજનો શુભ સંકેત જુઓ.",
      },
      ta: {
        title: "இன்றைய ராசி தயார்",
        body: "இன்று என்ன செய்யலாம், எதை தவிர்க்கலாம், அதிர்ஷ்ட குறிப்பு பாருங்கள்.",
      },
      te: {
        title: "ఈరోజు రాశి సిద్ధంగా ఉంది",
        body: "ఏం చేయాలి, ఏం తప్పించాలి, ఈరోజు శుభ సూచన చూడండి.",
      },
      kn: {
        title: "ಇಂದಿನ ರಾಶಿ ಸಿದ್ಧವಾಗಿದೆ",
        body: "ಏನು ಮಾಡಬೇಕು, ಏನು ತಪ್ಪಿಸಬೇಕು, ಇಂದಿನ ಶುಭ ಸೂಚನೆ ನೋಡಿ.",
      },
      ml: {
        title: "ഇന്നത്തെ രാശി തയ്യാറാണ്",
        body: "എന്ത് ചെയ്യണം, എന്ത് ഒഴിവാക്കണം, ഇന്നത്തെ ഭാഗ്യ സൂചന കാണൂ.",
      },
      pa: {
        title: "ਅੱਜ ਦੀ ਰਾਸ਼ੀ ਤਿਆਰ ਹੈ",
        body: "ਕੀ ਕਰਨਾ, ਕੀ ਨਹੀਂ ਕਰਨਾ ਅਤੇ ਅੱਜ ਦਾ ਸ਼ੁਭ ਸੰਕੇਤ ਵੇਖੋ।",
      },
      or: {
        title: "ଆଜିର ରାଶି ପ୍ରସ୍ତୁତ",
        body: "କଣ କରିବେ, କଣ ଏଡ଼ାଇବେ ଏବଂ ଆଜିର ଶୁଭ ସଙ୍କେତ ଦେଖନ୍ତୁ।",
      },
    },
  },
  focus: {
    image: "rashiom-focus.png",
    imageUrl:
      "https://i.ibb.co/JRGQgkhx/call-v-Qp-Lydoobc2kw-S79na-A5p5n-M.png",
    copy: {
      en: {
        title: "Your best move today",
        body: "One small action can shift the day. Open RashiOm before you decide.",
      },
      hi: {
        title: "आज का सही कदम",
        body: "एक छोटा निर्णय दिन बदल सकता है। फैसला लेने से पहले RashiOm खोलें।",
      },
      bn: {
        title: "আজকের সেরা পদক্ষেপ",
        body: "একটি ছোট সিদ্ধান্ত দিন বদলে দিতে পারে। আগে RashiOm খুলুন।",
      },
      mr: {
        title: "आजचा योग्य निर्णय",
        body: "एक छोटा निर्णय दिवस बदलू शकतो. आधी RashiOm उघडा.",
      },
      gu: {
        title: "આજનું યોગ્ય પગલું",
        body: "એક નાનો નિર્ણય દિવસ બદલી શકે છે. પહેલા RashiOm ખોલો.",
      },
      ta: {
        title: "இன்றைய நல்ல முடிவு",
        body: "ஒரு சிறிய செயல் நாளை மாற்றலாம். முடிவுக்கு முன் RashiOm திறக்கவும்.",
      },
      te: {
        title: "ఈరోజు సరైన అడుగు",
        body: "ఒక చిన్న నిర్ణయం రోజును మార్చవచ్చు. ముందు RashiOm తెరవండి.",
      },
      kn: {
        title: "ಇಂದಿನ ಸರಿಯಾದ ಹೆಜ್ಜೆ",
        body: "ಒಂದು ಸಣ್ಣ ನಿರ್ಧಾರ ದಿನವನ್ನು ಬದಲಾಯಿಸಬಹುದು. ಮೊದಲು RashiOm ತೆರೆಸಿ.",
      },
      ml: {
        title: "ഇന്നത്തെ ശരിയായ നീക്കം",
        body: "ഒരു ചെറിയ തീരുമാനം ദിവസം മാറ്റാം. ആദ്യം RashiOm തുറക്കൂ.",
      },
      pa: {
        title: "ਅੱਜ ਦਾ ਸਹੀ ਕਦਮ",
        body: "ਇੱਕ ਛੋਟਾ ਫੈਸਲਾ ਦਿਨ ਬਦਲ ਸਕਦਾ ਹੈ। ਪਹਿਲਾਂ RashiOm ਖੋਲ੍ਹੋ।",
      },
      or: {
        title: "ଆଜିର ଠିକ୍ ପଦକ୍ଷେପ",
        body: "ଗୋଟିଏ ଛୋଟ ନିଷ୍ପତ୍ତି ଦିନ ବଦଳାଇପାରେ। ପ୍ରଥମେ RashiOm ଖୋଲନ୍ତୁ।",
      },
    },
  },
  luckyTime: {
    image: "rashiom-lucky-time.png",
    imageUrl:
      "https://i.ibb.co/7x2zq2TX/call-3k58tx-Mw6-KDHC98lpq-Qxoz-G2.png",
    copy: {
      en: {
        title: "Lucky timing check",
        body: "Your afternoon energy has a clue. See your lucky time and color.",
      },
      hi: {
        title: "शुभ समय देखें",
        body: "दोपहर की ऊर्जा में संकेत है। अपना शुभ समय और रंग देखें।",
      },
      bn: {
        title: "শুভ সময় দেখুন",
        body: "দুপুরের শক্তিতে একটি ইঙ্গিত আছে। শুভ সময় ও রং দেখুন।",
      },
      mr: {
        title: "शुभ वेळ पाहा",
        body: "दुपारच्या ऊर्जेत संकेत आहे. शुभ वेळ आणि रंग पाहा.",
      },
      gu: {
        title: "શુભ સમય જુઓ",
        body: "બપોરની ઊર્જામાં સંકેત છે. તમારો શુભ સમય અને રંગ જુઓ.",
      },
      ta: {
        title: "அதிர்ஷ்ட நேரம் பாருங்கள்",
        body: "மதிய ஆற்றலில் ஒரு குறிப்பு உள்ளது. நேரமும் நிறமும் பாருங்கள்.",
      },
      te: {
        title: "శుభ సమయం చూడండి",
        body: "మధ్యాహ్న శక్తిలో ఒక సూచన ఉంది. సమయం, రంగు చూడండి.",
      },
      kn: {
        title: "ಶುಭ ಸಮಯ ನೋಡಿ",
        body: "ಮಧ್ಯಾಹ್ನದ ಶಕ್ತಿಯಲ್ಲಿ ಸೂಚನೆ ಇದೆ. ಸಮಯ ಮತ್ತು ಬಣ್ಣ ನೋಡಿ.",
      },
      ml: {
        title: "ഭാഗ്യ സമയം നോക്കൂ",
        body: "ഉച്ചതിരിഞ്ഞ ഊർജത്തിൽ ഒരു സൂചനയുണ്ട്. സമയം, നിറം കാണൂ.",
      },
      pa: {
        title: "ਸ਼ੁਭ ਸਮਾਂ ਵੇਖੋ",
        body: "ਦੁਪਹਿਰ ਦੀ ਊਰਜਾ ਵਿੱਚ ਇੱਕ ਸੰਕੇਤ ਹੈ। ਸਮਾਂ ਤੇ ਰੰਗ ਵੇਖੋ।",
      },
      or: {
        title: "ଶୁଭ ସମୟ ଦେଖନ୍ତୁ",
        body: "ଦୁପରିଆ ଶକ୍ତିରେ ଗୋଟିଏ ସଙ୍କେତ ଅଛି। ସମୟ ଓ ରଙ୍ଗ ଦେଖନ୍ତୁ।",
      },
    },
  },
  evening: {
    image: "rashiom-evening.png",
    imageUrl:
      "https://i.ibb.co/60tztLtN/call-mo-Krxo-S7fsos-Glcdr-DF9pz-Yj.png",
    copy: {
      en: {
        title: "Before the day closes",
        body: "See what to avoid this evening and how to keep your rashi balanced.",
      },
      hi: {
        title: "दिन खत्म होने से पहले",
        body: "आज शाम क्या टालना है और राशि संतुलन कैसे रखना है देखें।",
      },
      bn: {
        title: "দিন শেষের আগে",
        body: "আজ সন্ধ্যায় কী এড়াবেন আর রাশি কীভাবে ভারসাম্যে রাখবেন দেখুন।",
      },
      mr: {
        title: "दिवस संपण्यापूर्वी",
        body: "आज संध्याकाळी काय टाळावे आणि राशी संतुलित कशी ठेवावी पाहा.",
      },
      gu: {
        title: "દિવસ પૂરો થાય તે પહેલાં",
        body: "આજે સાંજે શું ટાળવું અને રાશિ સંતુલન કેવી રીતે રાખવું જુઓ.",
      },
      ta: {
        title: "நாள் முடிவதற்கு முன்",
        body: "இன்று மாலை எதை தவிர்க்கலாம், சமநிலை எப்படி வைக்கலாம் பாருங்கள்.",
      },
      te: {
        title: "రోజు ముగియకముందు",
        body: "ఈ సాయంత్రం ఏమి దూరంగా ఉంచాలి, రాశిని ఎలా సమతుల్యం చేయాలి చూడండి.",
      },
      kn: {
        title: "ದಿನ ಮುಗಿಯುವ ಮುನ್ನ",
        body: "ಇಂದು ಸಂಜೆ ಏನು ತಪ್ಪಿಸಬೇಕು, ರಾಶಿ ಸಮತೋಲನ ಹೇಗೆ ಇಡಬೇಕು ನೋಡಿ.",
      },
      ml: {
        title: "ദിവസം അവസാനിക്കും മുൻപ്",
        body: "ഇന്ന് വൈകിട്ട് എന്ത് ഒഴിവാക്കണം, രാശി സമതുലനം എങ്ങനെ നോക്കാം.",
      },
      pa: {
        title: "ਦਿਨ ਮੁੱਕਣ ਤੋਂ ਪਹਿਲਾਂ",
        body: "ਅੱਜ ਸ਼ਾਮ ਕੀ ਟਾਲਣਾ ਹੈ ਅਤੇ ਰਾਸ਼ੀ ਸੰਤੁਲਨ ਕਿਵੇਂ ਰੱਖਣਾ ਹੈ ਵੇਖੋ।",
      },
      or: {
        title: "ଦିନ ସରିବା ପୂର୍ବରୁ",
        body: "ଆଜି ସନ୍ଧ୍ୟାରେ କଣ ଏଡ଼ାଇବେ ଏବଂ ରାଶି ସନ୍ତୁଳନ କିପରି ରଖିବେ ଦେଖନ୍ତୁ।",
      },
    },
  },
  night: {
    image: "rashiom-night.png",
    imageUrl:
      "https://i.ibb.co/Dgtb2z3S/call-1go-R3-Sg-Ob37-BWTb7-QBu1-Kl3-N.png",
    copy: {
      en: {
        title: "Tomorrow starts tonight",
        body: "Read your quick rashi reflection and prepare your next lucky move.",
      },
      hi: {
        title: "कल की शुरुआत आज रात",
        body: "अपना छोटा राशि चिंतन पढ़ें और अगला शुभ कदम तैयार करें।",
      },
      bn: {
        title: "আগামীকাল শুরু আজ রাতেই",
        body: "ছোট রাশি ভাবনা পড়ুন আর পরের শুভ পদক্ষেপ তৈরি করুন।",
      },
      mr: {
        title: "उद्याची सुरुवात आज रात्री",
        body: "छोटे राशी चिंतन वाचा आणि पुढचा शुभ निर्णय ठरवा.",
      },
      gu: {
        title: "કાલની શરૂઆત આજ રાતે",
        body: "ટૂંકું રાશિ ચિંતન વાંચો અને આગામી શુભ પગલું તૈયાર કરો.",
      },
      ta: {
        title: "நாளை இன்று இரவே தொடங்கும்",
        body: "சிறு ராசி சிந்தனையை படித்து அடுத்த நல்ல படியை தயார் செய்யுங்கள்.",
      },
      te: {
        title: "రేపు ఈ రాత్రే మొదలవుతుంది",
        body: "చిన్న రాశి ఆలోచన చదివి మీ తదుపరి శుభ అడుగు సిద్ధం చేసుకోండి.",
      },
      kn: {
        title: "ನಾಳೆ ಇಂದೇ ರಾತ್ರಿ ಶುರು",
        body: "ಸಣ್ಣ ರಾಶಿ ಚಿಂತನೆ ಓದಿ ಮುಂದಿನ ಶುಭ ಹೆಜ್ಜೆ ಸಿದ್ಧಪಡಿಸಿ.",
      },
      ml: {
        title: "നാളെ ഇന്നിറവിൽ തുടങ്ങുന്നു",
        body: "ചെറിയ രാശി ചിന്ത വായിച്ച് അടുത്ത ഭാഗ്യ നീക്കം തയ്യാറാക്കൂ.",
      },
      pa: {
        title: "ਕੱਲ੍ਹ ਅੱਜ ਰਾਤ ਤੋਂ ਸ਼ੁਰੂ",
        body: "ਛੋਟੀ ਰਾਸ਼ੀ ਸੋਚ ਪੜ੍ਹੋ ਅਤੇ ਅਗਲਾ ਸ਼ੁਭ ਕਦਮ ਤਿਆਰ ਕਰੋ।",
      },
      or: {
        title: "ଆସନ୍ତାକାଲି ଆଜି ରାତିରୁ",
        body: "ଛୋଟ ରାଶି ଚିନ୍ତନ ପଢ଼ନ୍ତୁ ଏବଂ ପରବର୍ତ୍ତୀ ଶୁଭ ପଦକ୍ଷେପ ପ୍ରସ୍ତୁତ କରନ୍ତୁ।",
      },
    },
  },
};

Deno.serve(async (request) => {
  if (request.method !== "POST") {
    return json({ error: "Method not allowed." }, 405);
  }

  const configuredSecret = Deno.env.get("RASHIOM_DAILY_PUSH_SECRET");
  const requestSecret = request.headers.get("x-rashiom-cron-secret");
  if (!configuredSecret || requestSecret !== configuredSecret) {
    return json({ error: "Unauthorized." }, 401);
  }

  let payload: { campaign?: CampaignKey };
  try {
    payload = await request.json();
  } catch (_) {
    return json({ error: "Invalid JSON body." }, 400);
  }

  if (!payload.campaign || !(payload.campaign in notificationCampaigns)) {
    return json({ error: "Unsupported campaign." }, 400);
  }

  const result = await sendLocalizedNotificationCampaign(payload.campaign);
  return json({ ok: true, ...result });
});

async function sendLocalizedNotificationCampaign(campaignKey: CampaignKey) {
  const projectId = requireEnv("FIREBASE_PROJECT_ID");
  const token = await firebaseAccessToken();
  const campaign = notificationCampaigns[campaignKey];
  const today = new Date().toISOString().slice(0, 10);

  const results = await Promise.allSettled(
    notificationLanguages.map((language) => {
      const copy = campaign.copy[language];
      return sendFcmMessage(projectId, token, {
        message: {
          topic: `lang_${language}`,
          notification: {
            title: copy.title,
            body: copy.body,
            image: campaign.imageUrl,
          },
          android: {
            priority: "HIGH",
            notification: {
              channel_id: "firebase_push",
              icon: "notification",
              color: "#7C3AED",
              image: campaign.imageUrl,
            },
          },
          data: {
            campaign: campaignKey,
            campaignId: `daily_${campaignKey}_${today}`,
            language,
            route: "/daily-horoscope",
            image: campaign.image,
            imageUrl: campaign.imageUrl,
            title: copy.title,
            body: copy.body,
          },
        },
      });
    }),
  );

  const failures = results
    .map((result, index) => ({ result, language: notificationLanguages[index] }))
    .filter(({ result }) => result.status === "rejected")
    .map(({ result, language }) => ({
      language,
      error: result.status === "rejected" ? String(result.reason) : "",
    }));

  await insertNotificationSendStats(
    campaignKey,
    campaign,
    today,
    results,
  );

  if (failures.length > 0) {
    console.error("Some daily push sends failed.", {
      campaign: campaignKey,
      failures,
    });
  }

  return {
    campaign: campaignKey,
    sent: notificationLanguages.length - failures.length,
    failed: failures.length,
    failures,
  };
}

async function insertNotificationSendStats(
  campaignKey: CampaignKey,
  campaign: { imageUrl: string; copy: NotificationCopy },
  today: string,
  results: PromiseSettledResult<unknown>[],
) {
  const rows = notificationLanguages.map((language, index) => {
    const result = results[index];
    const copy = campaign.copy[language];
    return {
      campaign: campaignKey,
      campaign_id: `daily_${campaignKey}_${today}`,
      language,
      topic: `lang_${language}`,
      sent_count: result.status === "fulfilled" ? 1 : 0,
      failed_count: result.status === "rejected" ? 1 : 0,
      title: copy.title,
      body: copy.body,
      image_url: campaign.imageUrl,
      failure: result.status === "rejected" ? String(result.reason) : null,
    };
  });

  try {
    await insertRows("notification_send_stats", rows);
  } catch (error) {
    console.error("Notification send stats insert failed.", String(error));
  }
}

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

async function sendFcmMessage(
  projectId: string,
  token: string,
  payload: unknown,
) {
  const response = await fetch(
    `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`,
    {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${token}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify(payload),
    },
  );

  if (!response.ok) {
    throw new Error(
      `FCM send failed ${response.status}: ${await response.text()}`,
    );
  }

  return response.json();
}

async function firebaseAccessToken() {
  const now = Math.floor(Date.now() / 1000);
  const assertion = await signJwt({
    iss: requireEnv("FIREBASE_CLIENT_EMAIL"),
    scope: fcmScope,
    aud: firebaseTokenUrl,
    iat: now,
    exp: now + 3600,
  });

  const response = await fetch(firebaseTokenUrl, {
    method: "POST",
    headers: {"Content-Type": "application/x-www-form-urlencoded"},
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion,
    }),
  });

  const data = await response.json();
  if (!response.ok || !data.access_token) {
    throw new Error(`Firebase auth failed: ${JSON.stringify(data)}`);
  }

  return data.access_token as string;
}

async function signJwt(payload: Record<string, unknown>) {
  const header = { alg: "RS256", typ: "JWT" };
  const encodedHeader = base64Url(JSON.stringify(header));
  const encodedPayload = base64Url(JSON.stringify(payload));
  const input = `${encodedHeader}.${encodedPayload}`;
  const key = await crypto.subtle.importKey(
    "pkcs8",
    pemToArrayBuffer(requireEnv("FIREBASE_PRIVATE_KEY")),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    new TextEncoder().encode(input),
  );

  return `${input}.${base64Url(signature)}`;
}

function pemToArrayBuffer(pem: string) {
  const normalizedPem = pem.replace(/\\n/g, "\n");
  const base64 = normalizedPem
    .replace("-----BEGIN PRIVATE KEY-----", "")
    .replace("-----END PRIVATE KEY-----", "")
    .replace(/\s/g, "");
  const binary = atob(base64);
  const bytes = new Uint8Array(binary.length);
  for (let index = 0; index < binary.length; index += 1) {
    bytes[index] = binary.charCodeAt(index);
  }
  return bytes.buffer;
}

function base64Url(value: string | ArrayBuffer) {
  const bytes = typeof value === "string"
    ? new TextEncoder().encode(value)
    : new Uint8Array(value);
  let binary = "";
  bytes.forEach((byte) => {
    binary += String.fromCharCode(byte);
  });
  return btoa(binary)
    .replace(/\+/g, "-")
    .replace(/\//g, "_")
    .replace(/=+$/g, "");
}

function requireEnv(name: string) {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`${name} is not configured.`);
  return value;
}

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {"Content-Type": "application/json"},
  });
}
