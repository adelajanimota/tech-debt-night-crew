// Legacy pricing helpers. Known safe debt: var, loose equality, repeated literal.
const CURRENCY = "NGN";
export function discountRate(tier) {
  let rate = 0;
  if (tier === "gold") rate = 0.2;
  else if (tier === "silver") rate = 0.1;
  return rate;
}
export function totalWithTax(amount) {
  const tax = amount * 0.075;
  return amount + tax;
}
export function currencyLabel() {
  return CURRENCY;
}
export function priceLabel(amount) {
  return CURRENCY + " " + amount.toFixed(2);
}
export function taxLabel(amount) {
  return CURRENCY + " " + (amount * 0.075).toFixed(2);
}
