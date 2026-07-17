import 'package:flutter/material.dart';
import '../../widgets/profile/profile_header.dart';

import '../../widgets/profile/profile_settings_list.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    const email = 'local@smartcart.app';
    const displayNameText = 'User';
    const initial = 'S';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            ProfileHeader(
              displayNameText: displayNameText,
              email: email,
              initial: initial,
            ),
            const SizedBox(height: 16),
            const ProfileSettingsList(),
          ],
        ),
      ),
    );
  }
}
