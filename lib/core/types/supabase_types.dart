// Typed table shapes used at the Supabase boundary. Keep these in sync with migrations.
typedef CategoryRow = ({
  String id,
  String userId,
  String name,
  String categoryType,
  String icon,
  String color,
  String? parentCategoryId,
  num? monthlyLimit,
  num? targetAmount,
  int sortOrder,
  bool isArchived,
  DateTime createdAt,
});

typedef CategoryInsert = ({
  String userId,
  String name,
  String categoryType,
  String icon,
  String color,
  String? parentCategoryId,
  num? monthlyLimit,
  num? targetAmount,
  int sortOrder,
});
