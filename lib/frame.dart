import 'package:flutter/material.dart';

class Panel extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const Panel(this.title, this.children, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              for (final item in children)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: item,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class MenuItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback action;
  const MenuItem(this.label, this.icon, this.action, {super.key});
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(label),
      trailing: const Icon(Icons.chevron_right),
      onTap: action,
    ),
  );
}

Future<T?> openPage<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push<T>(MaterialPageRoute<T>(builder: (_) => page));
