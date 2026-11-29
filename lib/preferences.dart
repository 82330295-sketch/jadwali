/*
Card that lets the student choose the preferences used to rank the schedules:
  - radio buttons: any time, morning or evening classes
  - checkboxes: preferred doctors (one checkbox for each doctor in the courses)
  - dropdown: maximum days on campus
  - checkbox: fewer gaps between classes
The card does not keep any data itself. When something changes it updates the
Preferences object and calls updatePreferences, so the home page can call setState.
 */

import 'package:flutter/material.dart';
import 'course.dart';

class PreferencesCard extends StatelessWidget {
  const PreferencesCard({
    required this.prefs,
    required this.doctors,
    required this.updatePreferences,
    super.key,
  });
  final Preferences prefs;
  final List<String> doctors; // every doctor that teaches a section
  final Function(Preferences) updatePreferences;

  // small bold title above each preference
  Widget _title(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: navy),
          const SizedBox(width: 8),
          // Expanded lets a long title wrap instead of overflowing the row
          Expanded(
            child: Text(text,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // one radio button. The group value and onChanged are given once to the
  // RadioGroup around the three buttons (in the new Flutter versions, the
  // groupValue is no longer written on every Radio).
  Widget _timeRadio(String value, String label) {
    return RadioListTile<String>(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(fontSize: 15)),
      value: value,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. time of day
            _title(Icons.wb_sunny_outlined, 'Time of day'),
            RadioGroup<String>(
              groupValue: prefs.timeOfDay, // the selected button: 'any', 'morning' or 'evening'
              onChanged: (String? selected) {
                prefs.timeOfDay = selected!;
                updatePreferences(prefs);
              },
              child: Column(
                children: [
                  _timeRadio('any', 'Any time'),
                  _timeRadio('morning', 'Morning classes'),
                  _timeRadio('evening', 'Evening classes'),
                ],
              ),
            ),

            // 2. preferred doctors
            _title(Icons.person_outline, 'Preferred doctors'),
            if (doctors.isEmpty)
              const Text('Doctors appear here after you add sections.',
                  style: TextStyle(color: Colors.grey)),
            for (String doctor in doctors)
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(doctor, style: const TextStyle(fontSize: 15)),
                value: prefs.doctors.contains(doctor),
                onChanged: (bool? value) {
                  if (value == true) {
                    prefs.doctors.add(doctor);
                  } else {
                    prefs.doctors.remove(doctor);
                  }
                  updatePreferences(prefs);
                },
              ),

            // 3. maximum days on campus
            _title(Icons.event_available, 'Maximum days on campus'),
            const SizedBox(height: 6),
            DropdownMenu<int>(
              width: 200,
              initialSelection: prefs.maxDays,
              onSelected: (int? value) {
                prefs.maxDays = value!;
                updatePreferences(prefs);
              },
              dropdownMenuEntries: const [
                DropdownMenuEntry(value: 0, label: 'No limit'),
                DropdownMenuEntry(value: 2, label: '2 days'),
                DropdownMenuEntry(value: 3, label: '3 days'),
                DropdownMenuEntry(value: 4, label: '4 days'),
                DropdownMenuEntry(value: 5, label: '5 days'),
              ],
            ),

            // 4. fewer gaps
            const SizedBox(height: 6),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.compress, color: navy),
              title: const Text('Fewer gaps between classes',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              subtitle: const Text('Less waiting time on campus'),
              value: prefs.fewerGaps,
              onChanged: (bool? value) {
                prefs.fewerGaps = value!;
                updatePreferences(prefs);
              },
            ),
          ],
        ),
      ),
    );
  }
}
