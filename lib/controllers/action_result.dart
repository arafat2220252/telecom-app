class ActionResult {
  const ActionResult._({
    required this.isSuccess,
    required this.message,
  });

  factory ActionResult.success(String message) =>
      ActionResult._(isSuccess: true, message: message);

  factory ActionResult.failure(String message) =>
      ActionResult._(isSuccess: false, message: message);

  final bool isSuccess;
  final String message;

  bool get isFailure => !isSuccess;
}
