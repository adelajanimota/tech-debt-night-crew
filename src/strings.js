// Legacy string helpers. Known safe debt: loose equality, repeated literal.
export function isBlank(value) {
  return value == "" || value == null;
}
export function slugify(text) {
  return text.trim().toLowerCase().replace(/\s+/g, "-");
}
export function greeting(name) {
  return "Hello, " + name + "!";
}
export function farewell(name) {
  return "Hello, " + name + ", see you soon.";
}
export function welcome(name) {
  return "Hello, " + name + ", welcome back.";
}
