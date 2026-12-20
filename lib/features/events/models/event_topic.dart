class EventTopics {
  static String? normalize(String? category) {
    final value = category?.trim().toLowerCase();
    return value == null || value.isEmpty ? null : value;
  }

  static String label(String topic) => topic;
}
