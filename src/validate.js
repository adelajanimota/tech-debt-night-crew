// Legacy validation helpers. Known safe debt: loose equality, var.
export function isValidAge(age) {
  const ok = age >= 18 && age <= 120;
  return ok;
}
export function isAdmin(role) {
  return role == "admin";
}
export function isMember(role) {
  return role == "member" || role == "admin";
}
