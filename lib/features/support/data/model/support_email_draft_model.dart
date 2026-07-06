class SupportEmailDraftModel {
  final String recipient;
  final String subject;
  final String body;

  const SupportEmailDraftModel({
    this.recipient = 'support@sylviabond.com',
    required this.subject,
    required this.body,
  });

  Uri toUri() {
    final String query =
        'subject=${Uri.encodeComponent(subject.trim())}&body=${Uri.encodeComponent(body.trim())}';
    return Uri.parse('mailto:$recipient?$query');
  }
}
