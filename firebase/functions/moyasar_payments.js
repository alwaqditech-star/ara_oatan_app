const functions = require("firebase-functions");
const axios = require("axios");

const MOYSAR_API = "https://api.moyasar.com/v1/payments";

function moyasarAuthHeader() {
  const key =
    process.env.MOYSAR_SECRET_KEY ||
    (functions.config().moyasar && functions.config().moyasar.secret_key);
  if (!key) {
    throw new functions.https.HttpsError(
      "failed-precondition",
      "Moyasar secret key is not configured.",
    );
  }
  return `Basic ${Buffer.from(`${key}:`).toString("base64")}`;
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

exports.createMoyasarPayment = functions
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

    const payload = {
      amount: Math.round(amount),
      currency: "SAR",
      description: sanitizeString(data.description, 512) || "Toury booking",
      callback_url: "https://touritaxi.odoo.com/tmt-lm-lj",
      source: {
        type: "creditcard",
        name: sanitizeString(data.name, 128),
        number: sanitizeString(data.number, 32).replace(/\s/g, ""),
        cvc: sanitizeString(data.cvc, 8),
        month: sanitizeString(data.month, 2),
        year: sanitizeString(data.year, 4),
      },
    };

    try {
      const response = await axios.post(MOYSAR_API, payload, {
        headers: {
          Authorization: moyasarAuthHeader(),
          "Content-Type": "application/json",
        },
        timeout: 30000,
      });
      return response.data;
    } catch (error) {
      const message =
        error.response?.data?.message ||
        error.response?.data?.error ||
        error.message ||
        "Payment creation failed.";
      console.error("createMoyasarPayment:", message);
      throw new functions.https.HttpsError("internal", message);
    }
  });

exports.getMoyasarPayment = functions
  .region("us-central1")
  .https.onCall(async (data, context) => {
    requireAuth(context);

    const paymentId = sanitizeString(data.id, 64);
    if (!paymentId) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Payment id is required.",
      );
    }

    try {
      const response = await axios.get(`${MOYSAR_API}/${paymentId}`, {
        headers: {
          Authorization: moyasarAuthHeader(),
          "Content-Type": "application/json",
        },
        timeout: 30000,
      });
      return response.data;
    } catch (error) {
      const message =
        error.response?.data?.message ||
        error.response?.data?.error ||
        error.message ||
        "Payment lookup failed.";
      console.error("getMoyasarPayment:", message);
      throw new functions.https.HttpsError("internal", message);
    }
  });

exports.refundMoyasarPayment = functions
  .region("us-central1")
  .https.onCall(async (data, context) => {
    requireAuth(context);

    const paymentId = sanitizeString(data.id, 64);
    if (!paymentId) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Payment id is required.",
      );
    }

    const amount = data.amount;
    const body =
      amount != null && Number.isFinite(Number(amount))
        ? { amount: Math.round(Number(amount)) }
        : {};

    try {
      const response = await axios.post(
        `${MOYSAR_API}/${paymentId}/refund`,
        body,
        {
          headers: {
            Authorization: moyasarAuthHeader(),
            "Content-Type": "application/json",
          },
          timeout: 30000,
        },
      );
      return response.data;
    } catch (error) {
      const message =
        error.response?.data?.message ||
        error.response?.data?.error ||
        error.message ||
        "Payment refund failed.";
      console.error("refundMoyasarPayment:", message);
      throw new functions.https.HttpsError("internal", message);
    }
  });
