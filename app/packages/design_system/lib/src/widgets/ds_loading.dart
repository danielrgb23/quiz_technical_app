import 'package:material_ui/material_ui.dart';

class DsLoading extends StatelessWidget {
  const DsLoading({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: const CircularProgressIndicator(),
      ),
    );
  }
}
