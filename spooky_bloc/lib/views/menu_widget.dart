import 'package:flutter/material.dart';

class MenuWidget extends StatelessWidget {
  final Function(String) onItemClick;

  const MenuWidget({super.key, required this.onItemClick});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1B1464),
      padding: const EdgeInsets.only(top: 60, left: 20, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 48,
            backgroundImage: AssetImage('assets/1.jpg'), // pon la imagen que quieras
          ),
          const SizedBox(height: 16),
          const Text(
            'Menú Principal',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 32),
          _item('Inicio', Icons.home),
          _item('Mi Música', Icons.library_music),
          _item('Configuración', Icons.settings),
          _item('Acerca de', Icons.info_outline),
          const Spacer(),
          _item('Salir', Icons.exit_to_app),
        ],
      ),
    );
  }

  Widget _item(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: InkWell(
        onTap: () => onItemClick(title),
        child: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
