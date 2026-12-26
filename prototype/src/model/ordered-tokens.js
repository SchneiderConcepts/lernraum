export function isTokenOrder(tokens, available) {
  return Array.isArray(tokens) && new Set(tokens).size === tokens.length &&
    tokens.every(token => available.has(token));
}

export function changeTokenOrder(tokens, { type, token }, available) {
  if (type === 'clear') return tokens.length ? [] : tokens;
  if (!available.has(token)) return tokens;
  const index = tokens.indexOf(token);
  if (type === 'add') return index < 0 ? [...tokens, token] : tokens;
  if (index < 0) return tokens;
  if (type === 'remove') return tokens.filter(item => item !== token);
  const target = type === 'earlier' ? index - 1 : type === 'later' ? index + 1 : index;
  if (target === index || target < 0 || target >= tokens.length) return tokens;
  const next = [...tokens];
  [next[index], next[target]] = [next[target], next[index]];
  return next;
}
