import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:cognexiai_safar/features/train/models/train_traveller.dart';

class TrainTravellerSection extends StatelessWidget {
  const TrainTravellerSection({
    super.key,
    required this.travellers,
    required this.maxTravellers,
    required this.validationErrors,
    required this.onAdd,
    required this.onRemove,
    required this.onUpdate,
  });

  final List<TrainTraveller> travellers;
  final int maxTravellers;
  final Map<int, String> validationErrors;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final void Function(int id, TrainTraveller updatedTraveller) onUpdate;

  @override
  Widget build(BuildContext context) {
    final slotsRemaining = maxTravellers - travellers.length;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Travellers',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: slotsRemaining > 0 ? onAdd : null,
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              travellers.isEmpty
                  ? 'Add at least one traveller to continue.'
                  : '$slotsRemaining slots remaining',
            ),
            const SizedBox(height: 14),
            if (travellers.isEmpty)
              const _EmptyTravellerState()
            else
              Column(
                children: travellers
                    .map(
                      (traveller) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _TravellerCard(
                          traveller: traveller,
                          errorMessage: validationErrors[traveller.id],
                          onRemove: () => onRemove(traveller.id),
                          onChanged: (updatedTraveller) =>
                              onUpdate(traveller.id, updatedTraveller),
                        ),
                      ),
                    )
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _TravellerCard extends StatelessWidget {
  const _TravellerCard({
    required this.traveller,
    required this.errorMessage,
    required this.onRemove,
    required this.onChanged,
  });

  final TrainTraveller traveller;
  final String? errorMessage;
  final VoidCallback onRemove;
  final ValueChanged<TrainTraveller> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FBFC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'TrainTraveller ${traveller.id}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          TextFormField(
            key: ValueKey('traveller-name-${traveller.id}'),
            initialValue: traveller.fullName,
            decoration: const InputDecoration(
              labelText: 'Full name',
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.words,
            onChanged: (value) =>
                onChanged(traveller.copyWith(fullName: value)),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  key: ValueKey('traveller-age-${traveller.id}'),
                  initialValue: traveller.age,
                  decoration: const InputDecoration(
                    labelText: 'Age',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (value) =>
                      onChanged(traveller.copyWith(age: value)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey(
                      'traveller-gender-${traveller.id}-${traveller.gender}'),
                  initialValue:
                      traveller.gender.isEmpty ? null : traveller.gender,
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    border: OutlineInputBorder(),
                  ),
                  items: const ['Male', 'Female', 'Other']
                      .map(
                        (item) => DropdownMenuItem<String>(
                            value: item, child: Text(item)),
                      )
                      .toList(),
                  onChanged: (value) {
                    onChanged(traveller.copyWith(gender: value ?? ''));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey(
                    'traveller-berth-${traveller.id}-${traveller.berthPreference}',
                  ),
                  initialValue: traveller.berthPreference,
                  decoration: const InputDecoration(
                    labelText: 'Berth preference',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    'No Preference',
                    'Lower',
                    'Middle',
                    'Upper',
                    'Side Lower',
                    'Side Upper',
                  ]
                      .map(
                        (item) => DropdownMenuItem<String>(
                          value: item,
                          child: Text(item),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => onChanged(
                    traveller.copyWith(
                      berthPreference: value ?? 'No Preference',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey(
                    'traveller-food-${traveller.id}-${traveller.foodPreference}',
                  ),
                  initialValue: traveller.foodPreference,
                  decoration: const InputDecoration(
                    labelText: 'Food preference',
                    border: OutlineInputBorder(),
                  ),
                  items: const ['Veg', 'Non-Veg', 'Jain']
                      .map(
                        (item) => DropdownMenuItem<String>(
                          value: item,
                          child: Text(item),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => onChanged(
                    traveller.copyWith(foodPreference: value ?? 'Veg'),
                  ),
                ),
              ),
            ],
          ),
          if (errorMessage != null && errorMessage!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  errorMessage!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyTravellerState extends StatelessWidget {
  const _EmptyTravellerState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black12),
      ),
      child: const Text(
        'Travellers you add here will be used to calculate fares and validate booking details.',
      ),
    );
  }
}
