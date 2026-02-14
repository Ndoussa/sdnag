import 'package:flutter/material.dart';
// ✅ ChampTexte devient champTexte (respecte lowerCamelCase)
Widget champTexte({required TextEditingController controller, required String label}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
  );
}

// ✅ BoutonDate avec paramètre key nommé
class BoutonDate extends StatelessWidget {
  final String label;
  final DateTime? selectedDate;
  final void Function(DateTime) onSelect;

  const BoutonDate({
    super.key,
    required this.label,
    required this.selectedDate,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      subtitle: Text(
        selectedDate != null
            ? '${selectedDate!.toLocal()}'.split(' ')[0]
            : "Aucune date",
      ),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime.now(),
        );
        if (picked != null) onSelect(picked);
      },
    );
  }
}

// ✅ BoutonHeure avec paramètre key nommé
class BoutonHeure extends StatelessWidget {
  final String label;
  final TimeOfDay? selectedTime;
  final void Function(TimeOfDay) onSelect;

  const BoutonHeure({
    super.key,
    required this.label,
    required this.selectedTime,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      subtitle: Text(
        selectedTime != null
            ? selectedTime!.format(context)
            : "Aucune heure",
      ),
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.now(),
        );
        if (picked != null) onSelect(picked);
      },
    );
  }
}
