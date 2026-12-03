/// The two roles that use the field app. [code] is the role code from the
/// identity schema (axil-rep-DB AXILR-41) that the BE puts in the `role`
/// claim and returns from `/me`.
enum FieldRole {
  medical('medical_rep'),
  sales('sales_rep');

  const FieldRole(this.code);

  final String code;

  /// Field roles held by a user, in a stable order (medical first).
  static List<FieldRole> fromRoleCodes(Iterable<String> codes) {
    final held = codes.toSet();
    return FieldRole.values.where((r) => held.contains(r.code)).toList();
  }

  static FieldRole? fromCode(String? code) {
    for (final role in FieldRole.values) {
      if (role.code == code) return role;
    }
    return null;
  }
}
