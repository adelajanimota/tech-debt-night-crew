// Legacy date helpers. Known safe debt: var, unused variable.
export function isWeekend(dayIndex) {
  var weekend = dayIndex === 0 || dayIndex === 6;
  return weekend;
}
export function daysBetween(a, b) {
  var ms = Math.abs(b - a);
  return Math.round(ms / 86400000);
}
