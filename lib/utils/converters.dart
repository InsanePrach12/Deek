// Supabase returns dynamic JSON values, often as num (int/double). 
// These helpers safely convert them to the expected Dart types.

int asInt(dynamic v) => (v as num).toInt();
double asDouble(dynamic v) => (v as num).toDouble();