import 'package:flutter/material.dart';

import '../models/content.dart';

class LevelCard extends StatelessWidget {
  final Level level;
  final VoidCallback? onTap;

  const LevelCard({super.key, required this.level, this.onTap});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${level.code} ${level.title}', style: textTheme.labelLarge),
              Text('${(level.progress * 100).round()}%',
                  style: textTheme.headlineSmall),
              LinearProgressIndicator(value: level.progress),
            ],
          ),
        ),
      ),
    );
  }
}
