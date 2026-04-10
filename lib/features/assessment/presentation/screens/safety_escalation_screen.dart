import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/app_card.dart';

class SafetyEscalationScreen extends StatelessWidget {
  const SafetyEscalationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Huong dan khan cap')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 48,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Vui long uu tien tim ho tro ngay bay gio',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  const Text(AppStrings.urgentDisclaimer),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hanh dong nen thuc hien ngay'),
                  SizedBox(height: 12),
                  Text('- Goi cap cuu dia phuong neu trieu chung nghiem trong hoac xuat hien dot ngot.'),
                  Text('- Den co so y te gan nhat neu co dau hieu the chat nguy cap nhu dau nguc, kho tho, ngat, yeu liet, noi kho.'),
                  Text('- Bao cho nguoi than, ban be, dong nghiep dang o gan de ban khong phai o mot minh.'),
                  Text('- Neu co y nghi tu lam hai ban than, hay lien he ngay voi duong day ho tro khung hoang tai khu vuc cua ban.'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => context.go('/home'),
              child: const Text('Quay lai trang chu'),
            ),
          ],
        ),
      ),
    );
  }
}
