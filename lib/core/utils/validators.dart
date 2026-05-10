abstract class AppValidators {
  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Informe o e-mail';
    final regex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    if (!regex.hasMatch(value.trim())) return 'E-mail inválido';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Informe a senha';
    if (value.length < 6) return 'Mínimo de 6 caracteres';
    return null;
  }

  static String? required(String? value, [String fieldName = 'Campo']) {
    if (value == null || value.trim().isEmpty) return '$fieldName é obrigatório';
    return null;
  }

  static String? positiveDouble(String? value, [String fieldName = 'Valor']) {
    if (value == null || value.trim().isEmpty) return '$fieldName é obrigatório';
    final parsed = double.tryParse(value.replaceAll(',', '.'));
    if (parsed == null) return '$fieldName inválido';
    if (parsed <= 0) return '$fieldName deve ser maior que zero';
    return null;
  }

  static String? positiveInt(String? value, [String fieldName = 'Quantidade']) {
    if (value == null || value.trim().isEmpty) return '$fieldName é obrigatória';
    final parsed = int.tryParse(value);
    if (parsed == null) return '$fieldName inválida';
    if (parsed <= 0) return '$fieldName deve ser maior que zero';
    return null;
  }
}
