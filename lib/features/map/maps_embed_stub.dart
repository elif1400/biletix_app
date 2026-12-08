import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

Widget buildGoogleMapsEmbedView({
  required String embedUrl,
  required String venueName,
  required double latitude,
  required double longitude,
  required VoidCallback onOpenDirections,
}) {
  return Container(
    color: AppColors.primaryLight,
    padding: const EdgeInsets.all(24),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.location_on_rounded, size: 42, color: AppColors.primary),
          ),
          const SizedBox(height: 14),
          Text(
            venueName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            'Konum: ${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onOpenDirections,
            icon: const Icon(Icons.directions_rounded, size: 18),
            label: const Text('Google Maps Uygulamasında Aç'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    ),
  );
}
