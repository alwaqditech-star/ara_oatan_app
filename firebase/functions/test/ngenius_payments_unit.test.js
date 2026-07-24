const assert = require("assert");
const fs = require("fs");
const path = require("path");

const paymentModule = require("../ngenius_payments.js");
const {
  extractPaymentUrl,
  normalizeStatus,
  sanitizeMerchantOrderReference,
  sessionIdFor,
} = paymentModule.__test;

assert.strictEqual(normalizeStatus("PURCHASED"), "paid");
assert.strictEqual(normalizeStatus("CAPTURED"), "paid");
assert.strictEqual(normalizeStatus("AUTHORISED"), "pending");
assert.strictEqual(normalizeStatus("STARTED"), "pending");
assert.strictEqual(normalizeStatus("DECLINED"), "failed");
assert.strictEqual(normalizeStatus("CANCELLED"), "failed");
assert.strictEqual(normalizeStatus("REFUNDED"), "refunded");

assert.strictEqual(
  extractPaymentUrl({_links: {payment: {href: "https://pay.example/order"}}}),
  "https://pay.example/order",
);
assert.strictEqual(extractPaymentUrl({}), null);

const first = sessionIdFor("user-1", "attempt-1");
assert.strictEqual(first, sessionIdFor("user-1", "attempt-1"));
assert.notStrictEqual(first, sessionIdFor("user-1", "attempt-2"));
assert.strictEqual(first.length, 64);

assert.strictEqual(
  sanitizeMerchantOrderReference("Touri Taxi / booking # 42"),
  "Touri-Taxi-booking-42",
);

const source = fs.readFileSync(
  path.join(__dirname, "..", "ngenius_payments.js"),
  "utf8",
);
for (const forbidden of [
  "cardNumber",
  "card_number",
  "cvv",
  "cvc",
  "cardholderName",
]) {
  assert.strictEqual(
    source.includes(forbidden),
    false,
    `Cloud Functions must not process ${forbidden}`,
  );
}

process.stdout.write("N-Genius unit checks passed.\n");
process.exit(0);
