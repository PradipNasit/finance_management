class ErrorMapper {
  static String toUserMessage(
    Object error, {
    String fallback = 'Something went wrong. Please try again.',
  }) {
    final message = error.toString().toLowerCase();

    if (_containsAny(message, ['socketexception', 'failed host lookup', 'network'])) {
      return 'No internet connection. Please check your network and try again.';
    }

    if (_containsAny(message, ['jwt expired', 'invalid jwt', 'token has expired'])) {
      return 'Your session expired. Please login again.';
    }

    if (_containsAny(message, ['invalid login credentials'])) {
      return 'Invalid email or password.';
    }

    if (_containsAny(message, ['email not confirmed'])) {
      return 'Please verify your email address before logging in.';
    }

    if (_containsAny(message, ['user already registered', 'already registered'])) {
      return 'This email is already registered. Please login instead.';
    }

    if (_containsAny(message, ['password should be at least', 'weak password'])) {
      return 'Password is too weak. Use at least 6 characters.';
    }

    if (_containsAny(message, ['permission denied', 'not authorized', 'row level security'])) {
      return 'You do not have permission to perform this action.';
    }

    if (_containsAny(message, ['duplicate key value', 'unique constraint'])) {
      return 'This record already exists.';
    }

    if (_containsAny(message, ['violates foreign key constraint'])) {
      return 'This item is linked to other data and cannot be changed right now.';
    }

    return fallback;
  }

  static bool _containsAny(String source, List<String> needles) {
    for (final n in needles) {
      if (source.contains(n)) return true;
    }
    return false;
  }
}

