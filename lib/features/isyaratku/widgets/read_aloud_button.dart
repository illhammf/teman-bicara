import 'package:flutter/material.dart';

class ReadAloudButton extends StatelessWidget {
  final VoidCallback onTap;

  const ReadAloudButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(minimumSize: const Size(0, 60)),
        icon: const Icon(Icons.volume_up_rounded, size: 28),
        label: const Text('Ucapkan kalimat', style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
