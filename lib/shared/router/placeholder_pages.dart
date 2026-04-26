import 'package:flutter/material.dart';

class LoginPlaceholderPage extends StatelessWidget {
  const LoginPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('Login — Phase 1')));
}

class RegisterPlaceholderPage extends StatelessWidget {
  const RegisterPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('Register — Phase 1')));
}

class HomePlaceholderPage extends StatelessWidget {
  const HomePlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('Deck List — Phase 2')));
}

class DeckDetailPlaceholderPage extends StatelessWidget {
  const DeckDetailPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('Deck Detail — Phase 3')));
}

class StudyPlaceholderPage extends StatelessWidget {
  const StudyPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('Study — Phase 4')));
}
