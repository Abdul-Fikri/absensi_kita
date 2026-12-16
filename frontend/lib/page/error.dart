import 'package:material_ui/material_ui.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';

class ErrorPage extends StatelessWidget {
  const ErrorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Scaffold(
            appBar: const Header(title: 'ERROR PAGE'),
            body: const Center(child: Text('ERROR PAGE')),
          ),
        ),
      ],
    );
  }
}
