String? validEmail(String? email) {
  if (email == null || email.isEmpty) {
    return 'Email cannot be empty';
  }

  // Check if the email ends with @gmail.com
  if (!email.endsWith('@gmail.com')) {
    return 'Email must end with @gmail.com'; // Custom error message
  }

  return null;
}

String? validatePassword(String? password) {
  final regex = RegExp(r'^(?=.*[!@#$%^&*(),.?":{}|<>]).{8,}$');

  if (password == null || password.isEmpty) {
    return 'Password cannot be empty';
  } else if (!regex.hasMatch(password)) {
    return 'Password must be at least 8 characters and contain at least one special character';
  }

  return null;
}

//----------------name-------------------------//

String? validName(String? name) {
  if (name == null || name.isEmpty) return "please enter your name ";

  // Must be 3 characters or more and only letters + spaces
  final regex = RegExp(r"^[a-zA-Z\s]{3,}$");
  if (!regex.hasMatch(name.trim())) {
    return "enter your full name ";
  }
  return null;
}

//========================phone number=====================//

String? validatePhone(String? value, ) {
  if (value == null || value.isEmpty) {
    return 'Phone number is required';
  }

  // Only digits
  final RegExp phoneRegExp = RegExp(r'^[0-9]+$');
  if (!phoneRegExp.hasMatch(value)) {
    return 'Phone number must contain only digits';
  }

  // Check length (example: 10 digits)
  if (value.length != 11) {
    return 'Phone number must be 11 digits';
  }
}
