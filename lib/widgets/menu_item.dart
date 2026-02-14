// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String description;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? backgroundColor;
  final Color? color; // ✅ Ajout du paramètre couleur
  final Badge? badge;

  const MenuItem({
    super.key,
    required this.icon,
    required this.label,
    required this.description,
    required this.onTap,
    this.iconColor,
    this.backgroundColor,
      this.color, // ✅ Ajout dans le constructeur
      this.badge,
      
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.indigo.withOpacity(0.3),
      color: backgroundColor ?? Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        leading: CircleAvatar(
          backgroundColor: (iconColor ?? Colors.indigo).withOpacity(0.1),
          radius: 26,
          child: Icon(icon, size: 30, color: iconColor ?? Colors.indigo),
        ),
        title: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(description),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
        onTap: onTap,
      ),
    );
  }
}
