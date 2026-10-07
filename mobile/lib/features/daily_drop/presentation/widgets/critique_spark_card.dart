import 'package:flutter/material.dart';

class CritiqueSparkCard extends StatelessWidget {
  final String prompt;

  const CritiqueSparkCard({
    super.key,
    required this.prompt,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.lightbulb_outline, size: 16, color: Color(0xFF2563EB)),
              SizedBox(width: 6),
              Text(
                'TODAY\'S DESIGN SPARK',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: Color(0xFF2563EB),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '“$prompt”',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.5,
              color: Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }
}
