import { test } from "node:test";
import assert from "node:assert/strict";
import { discountRate, totalWithTax, priceLabel, taxLabel, currencyLabel } from "../src/pricing.js";
import { isWeekend, daysBetween } from "../src/dates.js";
import { isBlank, slugify, greeting, farewell, welcome } from "../src/strings.js";
import { stockStatus, reorderPoint } from "../src/inventory.js";
import { isValidAge, isAdmin, isMember } from "../src/validate.js";
import { greet, unusedHelper } from "../src/sample-debt.js";

test("pricing", () => {
  assert.equal(discountRate("gold"), 0.2);
  assert.equal(discountRate("silver"), 0.1);
  assert.equal(discountRate("basic"), 0);
  assert.equal(totalWithTax(1000), 1075);
  assert.equal(currencyLabel(), "NGN");
  assert.equal(priceLabel(10), "NGN 10.00");
  assert.equal(taxLabel(1000), "NGN 75.00");
});
test("dates", () => {
  assert.equal(isWeekend(0), true);
  assert.equal(isWeekend(3), false);
  assert.equal(isWeekend(6), true);
  assert.equal(daysBetween(0, 86400000 * 3), 3);
});
test("strings", () => {
  assert.equal(isBlank(""), true);
  assert.equal(isBlank(null), true);
  assert.equal(isBlank(undefined), true);
  assert.equal(isBlank("x"), false);
  assert.equal(slugify("  Hello Night Crew "), "hello-night-crew");
  assert.equal(greeting("Ada"), "Hello, Ada!");
  assert.equal(farewell("Ada"), "Hello, Ada, see you soon.");
  assert.equal(welcome("Ada"), "Hello, Ada, welcome back.");
});
test("inventory", () => {
  assert.equal(stockStatus(0), "out-of-stock");
  assert.equal(stockStatus(3), "low-stock");
  assert.equal(stockStatus(20), "in-stock");
  assert.equal(reorderPoint(10, 4), 40);
});
test("validate", () => {
  assert.equal(isValidAge(18), true);
  assert.equal(isValidAge(17), false);
  assert.equal(isValidAge(121), false);
  assert.equal(isAdmin("admin"), true);
  assert.equal(isAdmin("member"), false);
  assert.equal(isMember("member"), true);
  assert.equal(isMember("guest"), false);
});
test("sample-debt", () => {
  assert.equal(greet("Ada"), "Hello, Ada");
  assert.equal(greet(null), "Hello, stranger");
  assert.equal(greet(undefined), "Hello, stranger");
  assert.equal(unusedHelper(), 42);
});
