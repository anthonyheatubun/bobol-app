import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class AppSkeletonBox extends StatelessWidget {
  const AppSkeletonBox({
    super.key,
    this.height = 16,
    this.width,
    this.radius = 12,
  });

  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: const [
        AppSkeletonBox(height: 150, radius: 20),
        Gap(14),
        AppSkeletonBox(height: 72, radius: 20),
        Gap(18),
        AppSkeletonBox(height: 18, width: 140),
        Gap(10),
        AppSkeletonBox(height: 210, radius: 20),
        Gap(18),
        AppSkeletonBox(height: 18, width: 120),
        Gap(10),
        AppSkeletonBox(height: 64, radius: 20),
        Gap(10),
        AppSkeletonBox(height: 64, radius: 20),
        Gap(10),
        AppSkeletonBox(height: 64, radius: 20),
      ],
    );
  }
}

class ListSkeleton extends StatelessWidget {
  const ListSkeleton({super.key, this.rows = 6});

  final int rows;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      itemCount: rows,
      separatorBuilder: (_, _) => const Gap(10),
      itemBuilder: (_, _) => const AppSkeletonBox(height: 72, radius: 20),
    );
  }
}
