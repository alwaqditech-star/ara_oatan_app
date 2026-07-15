const functions = require("firebase-functions/v1");
const axios = require("axios");

const PROD_IDENTITY =
  "https://api-gateway.ksa.ngenius-payments.com/identity/auth/access-token";
const PROD_GATEWAY_BASE =
  "https://api-gateway.ksa.ngenius-payments.com/transactions/outlets";
const SANDBOX_IDENTITY =
  "https://api-gateway.sandbox.ksa.ngenius-payments.com/identity/auth/access-token";
const SANDBOX_GATEWAY_BASE =
  "https://api-gateway.sandbox.ksa.ngenius-payments.com/transactions/outlets";

/** ARAA WATAN EST — من بوابة N-Genius KSA */
const DEFAULT_OUTLET_REF = "63c9f06b-19ad-4963-a8d8-50538be90f54";

function ngeniusConfig() {
  const cfg = (functions.config().ngenius || {});
  return {
    apiKey: process.env.NGENIUS_API_KEY || cfg.api_key || "",
    outletRef:
      process.env.NGENIUS_OUTLET_REF || cfg.outlet_ref || DEFAULT_OUTLET_REF,
    production:
      String(process.env.NGENIUS_PRODUCTION ?? cfg.production ?? "true") !==
      "false",
    realm: cfg.realm || "networkinternational",
  };
}

function requireAuth(context) {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Authentication required.",
    );
  }
}

function sanitizeString(value, maxLen = 256) {
  if (typeof value !== "string") return "";
  return value.trim().slice(0, maxLen);
}

function gatewayOutletBase() {
  const { outletRef, production } = ngeniusConfig();
  const base = production ? PROD_GATEWAY_BASE : SANDBOX_GATEWAY_BASE;
  return `${base}/${outletRef}`;
}

async function getAccessToken() {
  const { apiKey, production, realm } = ngeniusConfig();
  if (!apiKey) {
    throw new functions.https.HttpsError(
      "failed-precondition",
      "N-Genius API key is not configured.",
    );
  }

  const identityUrl = production ? PROD_IDENTITY : SANDBOX_IDENTITY;
  const response = await axios.post(
    identityUrl,
    { grant_type: "client_credentials", realm },
    {
      headers: {
        "Content-Type": "application/vnd.ni-identity.v1+json",
        Authorization: `Basic ${apiKey}`,
      },
      timeout: 30000,
    },
  );

  const token = response.data?.access_token;
  if (!token) {
    throw new functions.https.HttpsError(
      "internal",
      "N-Genius authentication failed.",
    );
  }
  return token;
}

function formatExpiry(month, year) {
  const m = sanitizeString(month, 2).padStart(2, "0");
  let y = sanitizeString(year, 4);
  if (y.length === 2) y = `20${y}`;
  if (y.length !== 4) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Invalid card expiry year.",
    );
  }
  return `${y}-${m}`;
}

function normalizeStatus(state) {
  const s = String(state || "").toUpperCase();
  if (
    ["PURCHASED", "CAPTURED", "AUTHORISED", "AUTHORIZED", "PAID"].includes(s)
  ) {
    return "paid";
  }
  if (["FAILED", "DECLINED", "CANCELLED", "CANCELED"].includes(s)) {
    return "failed";
  }
  return "pending";
}

function extract3dsUrl(data) {
  if (!data || typeof data !== "object") return null;
  const links = data._links || {};
  return (
    links["cnp:3ds"]?.href ||
    links["cnp:3ds2-authentication"]?.href ||
    links["cnp:3ds2-challenge-response"]?.href ||
    links.payment?.href ||
    null
  );
}

function sanitizeMerchantOrderReference(value) {
  const cleaned = sanitizeString(value, 37).replace(/[^a-zA-Z0-9-]/g, "-");
  return cleaned.replace(/-+/g, "-").replace(/^-|-$/g, "") || "TouryBooking";
}

function normalizePaymentResponse(data) {
  const orderRef = data.orderReference || data.reference || "";
  const state = data.state || "";
  const paymentRef = data.reference || "";

  return {
    id: orderRef || paymentRef,
    reference: paymentRef,
    orderReference: orderRef,
    paymentReference: paymentRef,
    status: normalizeStatus(state),
    state,
    source: {
      transaction_url: extract3dsUrl(data),
    },
    provider: "ngenius",
    ngenius: data,
  };
}

function normalizeOrderResponse(orderData) {
  const payments = orderData?._embedded?.payment || [];
  const payment = payments[0] || {};
  const state = payment.state || orderData?.state || "";
  const orderRef = orderData?.reference || payment.orderReference || "";

  return {
    id: orderRef,
    reference: payment.reference || orderRef,
    orderReference: orderRef,
    paymentReference: payment.reference || "",
    status: normalizeStatus(state),
    state,
    paymentState: state,
    source: {
      transaction_url:
        extract3dsUrl(payment) ||
        extract3dsUrl(orderData) ||
        orderData?._links?.payment?.href ||
        null,
    },
    provider: "ngenius",
    ngenius: orderData,
  };
}

function userFacingNGeniusError(error, fallback) {
  const errors = error.response?.data?.errors || [];
  const code = errors[0]?.errorCode || "";
  if (code === "configFetchError") {
    return (
      "Outlet card payments are not fully configured on N-Genius. " +
      "Complete merchant/outlet setup in the N-Genius portal, then retry."
    );
  }
  return (
    error.response?.data?.message ||
    errors[0]?.message ||
    error.response?.data?.error ||
    error.message ||
    fallback
  );
}

exports.createNGeniusPayment = functions
  .region("us-central1")
  .https.onCall(async (data, context) => {
    requireAuth(context);

    const amount = Number(data.amount);
    if (!Number.isFinite(amount) || amount <= 0) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Invalid payment amount.",
      );
    }

    const pan = sanitizeString(data.number, 32).replace(/\s/g, "");
    const cvv = sanitizeString(data.cvc, 8);
    const cardholderName = sanitizeString(data.name, 128) || "Cardholder";
    const description = sanitizeString(data.description, 512) || "Toury booking";

    if (!pan || !cvv) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Card number and CVV are required.",
      );
    }

    let expiry;
    try {
      expiry = formatExpiry(data.month, data.year);
    } catch (e) {
      throw e;
    }

    const token = await getAccessToken();
    const url = `${gatewayOutletBase()}/payment/card`;

    const payload = {
      order: {
        action: "PURCHASE",
        amount: {
          currencyCode: "SAR",
          value: Math.round(amount),
        },
        emailAddress: sanitizeString(data.email, 128) || undefined,
        merchantOrderReference: sanitizeMerchantOrderReference(description),
      },
      payment: {
        pan,
        expiry,
        cvv,
        cardholderName,
      },
    };

    try {
      const response = await axios.post(url, payload, {
        headers: {
          Authorization: `Bearer ${token}`,
          "Content-Type": "application/vnd.ni-payment.v2+json",
          Accept: "application/vnd.ni-payment.v2+json",
        },
        timeout: 45000,
      });
      return normalizePaymentResponse(response.data);
    } catch (error) {
      const message = userFacingNGeniusError(
        error,
        "N-Genius payment creation failed.",
      );
      console.error("createNGeniusPayment:", message, error.response?.data);
      throw new functions.https.HttpsError("internal", message);
    }
  });

exports.getNGeniusPayment = functions
  .region("us-central1")
  .https.onCall(async (data, context) => {
    requireAuth(context);

    const orderRef = sanitizeString(data.id, 64);
    if (!orderRef) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Order reference is required.",
      );
    }

    const token = await getAccessToken();
    const url = `${gatewayOutletBase()}/orders/${orderRef}`;

    try {
      const response = await axios.get(url, {
        headers: {
          Authorization: `Bearer ${token}`,
          Accept: "application/vnd.ni-payment.v2+json",
        },
        timeout: 30000,
      });
      return normalizeOrderResponse(response.data);
    } catch (error) {
      const message =
        error.response?.data?.message ||
        error.response?.data?.error ||
        error.message ||
        "N-Genius order lookup failed.";
      console.error("getNGeniusPayment:", message);
      throw new functions.https.HttpsError("internal", message);
    }
  });

exports.refundNGeniusPayment = functions
  .region("us-central1")
  .https.onCall(async (data, context) => {
    requireAuth(context);

    const orderRef = sanitizeString(data.id, 64);
    if (!orderRef) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Order reference is required.",
      );
    }

    const token = await getAccessToken();
    const cancelUrl = `${gatewayOutletBase()}/orders/${orderRef}/cancel`;

    try {
      const response = await axios.post(
        cancelUrl,
        {},
        {
          headers: {
            Authorization: `Bearer ${token}`,
            "Content-Type": "application/vnd.ni-payment.v2+json",
            Accept: "application/vnd.ni-payment.v2+json",
          },
          timeout: 30000,
        },
      );
      const normalized = normalizeOrderResponse(response.data);
      return { ...normalized, status: "refunded" };
    } catch (error) {
      const message =
        error.response?.data?.message ||
        error.response?.data?.error ||
        error.message ||
        "N-Genius refund/cancel failed.";
      console.error("refundNGeniusPayment:", message);
      throw new functions.https.HttpsError("internal", message);
    }
  });
