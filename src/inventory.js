// Legacy inventory helpers. Known safe debt: var, unused variable.
export function stockStatus(quantity) {
  var status = "in-stock";
  if (quantity <= 0) status = "out-of-stock";
  else if (quantity < 5) status = "low-stock";
  const warehouse = "Lagos";
  return status;
}
export function reorderPoint(dailySales, leadDays) {
  var point = dailySales * leadDays;
  return point;
}
