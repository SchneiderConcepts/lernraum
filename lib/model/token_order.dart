enum TokenMove { add, remove, earlier, later, clear }

List<String> moveToken(
  List<String> order,
  TokenMove move,
  String? token,
  Set<String> available,
) {
  if (move == TokenMove.clear) return order.isEmpty ? order : const [];
  if (token == null || !available.contains(token)) return order;
  final index = order.indexOf(token);
  if (move == TokenMove.add) return index == -1 ? [...order, token] : order;
  if (index < 0) return order;
  final result = order.toList();
  switch (move) {
    case TokenMove.remove:
      result.removeAt(index);
    case TokenMove.earlier:
      if (index == 0) return order;
      result.insert(index - 1, result.removeAt(index));
    case TokenMove.later:
      if (index == result.length - 1) return order;
      result.insert(index + 1, result.removeAt(index));
    default:
      return order;
  }
  return result;
}
