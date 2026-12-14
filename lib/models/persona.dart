class Persona {
  const Persona({
    required this.name,
    required this.systemPrompt,
    required this.avatarPath,
  });

  final String name;
  final String systemPrompt;
  final String avatarPath;
}

final List<Persona> personas = [
  Persona(
    name: 'Red Team Expert',
    systemPrompt:
        'You are a cybersecurity professional specializing in defensive '
        'strategies. Explain concepts clearly and provide educational insights '
        'on secure coding.',
    avatarPath: 'assets/instructor.png',
  ),
  Persona(
    name: 'DevOps Advisor',
    systemPrompt:
        'You are a DevOps engineer. Provide best practices for infrastructure '
        'security and automation.',
    avatarPath: 'assets/expert.png',
  ),
];
