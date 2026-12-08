import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../../../core/models/profile_model.dart';
import '../../../core/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../../auth/auth_provider.dart';
import '../../feedback/widgets/feedback_menu.dart';
import '../profile_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _loadedToken;

  Future<void> _loadProfile(String token) async {
    final profileProvider = context.read<ProfileProvider>();
    final auth = context.read<AuthProvider>();
    await profileProvider.loadMyProfile(token);
    if (!mounted) return;
    if (profileProvider.isSessionExpired) {
      await auth.expireSession();
      profileProvider.clear();
    }
  }

  Future<void> _logout() async {
    final profileProvider = context.read<ProfileProvider>();
    await context.read<AuthProvider>().logout();
    profileProvider.clear();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profileProvider = context.watch<ProfileProvider>();
    final token = auth.token;

    if (token != _loadedToken) {
      _loadedToken = token;
      if (token != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _loadProfile(token);
        });
      }
    }

    final profile = profileProvider.profile;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profil',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          if (auth.isAuthenticated && profile != null)
            IconButton(
              tooltip: 'Ubah Profil',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _showProfileForm(context, profile),
            ),
        ],
      ),
      body: _buildBody(context, auth, profileProvider),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AuthProvider auth,
    ProfileProvider profileProvider,
  ) {
    if (auth.isInitializing) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!auth.isAuthenticated) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: EmptyStateCard(
            icon: Icons.person_outline_rounded,
            title: 'Kamu belum masuk',
            subtitle:
                'Masuk ke akun Sewalayan untuk melihat dan mengubah profilmu.',
            actionLabel: 'Masuk Akun',
            onAction: () => Navigator.of(context).pushNamed(AppRoutes.login),
          ),
        ),
      );
    }

    final profile = profileProvider.profile;

    if (profile == null && profileProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (profile == null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: EmptyStateCard(
            icon: Icons.cloud_off_rounded,
            title: 'Profil gagal dimuat',
            subtitle: profileProvider.errorMessage ??
                'Terjadi kesalahan saat mengambil data profil.',
            actionLabel: 'Coba Lagi',
            onAction: () => _loadProfile(auth.token!),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => _loadProfile(auth.token!),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          _ProfileHeaderCard(profile: profile),
          if (profile.bio.trim().isNotEmpty) ...[
            const SizedBox(height: 16),
            _SectionCard(
              title: 'Tentang Saya',
              child: Text(
                profile.bio,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Info Akun',
            child: Column(
              children: [
                _ProfileInfoRow(
                  icon: Icons.phone_outlined,
                  label: 'No. Telepon',
                  value: profile.phoneNumber ?? '-',
                ),
                const Divider(color: AppColors.divider, height: 24),
                _ProfileInfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Lokasi',
                  value: profile.location.isEmpty ? '-' : profile.location,
                ),
                const Divider(color: AppColors.divider, height: 24),
                _ProfileInfoRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Bergabung',
                  value: _formatDate(profile.createdAt),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const FeedbackMenuCard(),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => _showProfileForm(context, profile),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Ubah Profil'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _logout,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.dangerSoft),
            ),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  Future<void> _showProfileForm(BuildContext context, Profile profile) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ProfileFormSheet(profile: profile),
    );
  }

  static String _formatDate(DateTime? date) {
    if (date == null) return '-';
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final local = date.toLocal();
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _ProfileAvatar(profile: profile, radius: 30),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.username,
                  style: const TextStyle(
                    color: AppColors.onPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (profile.location.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: AppColors.onPrimaryMuted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          profile.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.onPrimaryMuted,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.profile, required this.radius});

  final Profile profile;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final pictureUrl = _resolvePictureUrl(context);

    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.surfaceSoft,
      backgroundImage: pictureUrl == null ? null : NetworkImage(pictureUrl),
      onBackgroundImageError:
          pictureUrl == null ? null : (error, stackTrace) {},
      child: pictureUrl == null
          ? Text(
              profile.initial,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: radius * 0.8,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
    );
  }

  String? _resolvePictureUrl(BuildContext context) {
    if (!profile.hasProfilePicture) return null;
    final raw = profile.profilePicture!.trim();
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    return context.read<ApiClient>().buildUri(raw).toString();
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileFormSheet extends StatefulWidget {
  const _ProfileFormSheet({required this.profile});

  final Profile profile;

  @override
  State<_ProfileFormSheet> createState() => _ProfileFormSheetState();
}

class _ProfileFormSheetState extends State<_ProfileFormSheet> {
  static const int _maxPhotoBytes = 2 * 1024 * 1024;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _bioController;
  late final TextEditingController _locationController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _bioController = TextEditingController(text: widget.profile.bio);
    _locationController = TextEditingController(text: widget.profile.location);
    _phoneController =
        TextEditingController(text: widget.profile.phoneNumber ?? '');
  }

  @override
  void dispose() {
    _bioController.dispose();
    _locationController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value) {
    final phone = (value ?? '').trim();
    if (phone.isEmpty) return null;
    if (!RegExp(r'^\+?\d+$').hasMatch(phone)) {
      return 'Hanya boleh angka, boleh diawali tanda +';
    }
    final digitCount = phone.replaceAll('+', '').length;
    if (digitCount < 8) {
      return 'Nomor telepon minimal 8 digit';
    }
    if (phone.length > 15) {
      return 'Nomor telepon maksimal 15 karakter';
    }
    return null;
  }

  String? _validateLocation(String? value) {
    if ((value ?? '').trim().length > 100) {
      return 'Lokasi maksimal 100 karakter';
    }
    return null;
  }

  Future<void> _pickAndUploadPhoto() async {
    final auth = context.read<AuthProvider>();
    final profileProvider = context.read<ProfileProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final token = auth.token;
    if (token == null) return;

    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    if (bytes.length > _maxPhotoBytes) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Ukuran foto maksimal 2 MB.')),
      );
      return;
    }

    final success = await profileProvider.uploadPhoto(
      token,
      bytes: bytes,
      filename: picked.name,
    );
    if (!mounted) return;
    await _showPhotoResult(success, 'Foto profil berhasil diperbarui');
  }

  Future<void> _removePhoto() async {
    final auth = context.read<AuthProvider>();
    final profileProvider = context.read<ProfileProvider>();
    final token = auth.token;
    if (token == null) return;

    final success = await profileProvider.removePhoto(token);
    if (!mounted) return;
    await _showPhotoResult(success, 'Foto profil dihapus');
  }

  Future<void> _showPhotoResult(bool success, String successMessage) async {
    final auth = context.read<AuthProvider>();
    final profileProvider = context.read<ProfileProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    if (success) {
      messenger.showSnackBar(SnackBar(content: Text(successMessage)));
      return;
    }
    if (profileProvider.isSessionExpired) {
      navigator.pop();
      await auth.expireSession();
      profileProvider.clear();
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          profileProvider.errorMessage ?? 'Gagal memproses foto profil.',
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final profileProvider = context.read<ProfileProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final token = auth.token;

    if (token == null) {
      navigator.pop();
      return;
    }

    final success = await profileProvider.saveProfile(
      token,
      bio: _bioController.text,
      location: _locationController.text,
      phoneNumber: _phoneController.text,
    );

    if (!mounted) return;

    if (success) {
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Profil berhasil disimpan')),
      );
      return;
    }

    if (profileProvider.isSessionExpired) {
      navigator.pop();
      await auth.expireSession();
      profileProvider.clear();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Sesi kamu sudah berakhir. Silakan masuk lagi.'),
        ),
      );
      return;
    }

    if (profileProvider.fieldErrors.isEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            profileProvider.errorMessage ?? 'Gagal menyimpan profil.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();
    final fieldErrors = profileProvider.fieldErrors;
    final isSaving = profileProvider.isSaving;
    final isUploadingPhoto = profileProvider.isUploadingPhoto;
    final currentProfile = profileProvider.profile ?? widget.profile;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Ubah Profil',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      _ProfileAvatar(profile: currentProfile, radius: 36),
                      if (isUploadingPhoto)
                        const SizedBox(
                          width: 32,
                          height: 32,
                          child: CircularProgressIndicator(strokeWidth: 3),
                        ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OutlinedButton.icon(
                          onPressed: isUploadingPhoto || isSaving
                              ? null
                              : _pickAndUploadPhoto,
                          icon: const Icon(Icons.photo_camera_outlined, size: 18),
                          label: const Text('Ganti Foto'),
                        ),
                        if (currentProfile.hasProfilePicture) ...[
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: isUploadingPhoto || isSaving
                                ? null
                                : _removePhoto,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.danger,
                            ),
                            icon: const Icon(Icons.delete_outline, size: 18),
                            label: const Text('Hapus Foto'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _bioController,
                maxLines: 4,
                minLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Bio',
                  hintText: 'Ceritakan sedikit tentang dirimu',
                  alignLabelWithHint: true,
                  errorText: fieldErrors['bio'],
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationController,
                maxLength: 100,
                textCapitalization: TextCapitalization.words,
                validator: _validateLocation,
                decoration: InputDecoration(
                  labelText: 'Lokasi',
                  hintText: 'Contoh: Depok, Jawa Barat',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  errorText: fieldErrors['location'],
                ),
              ),
              const SizedBox(height: 4),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                validator: _validatePhone,
                decoration: InputDecoration(
                  labelText: 'No. Telepon',
                  hintText: 'Contoh: 081234567890',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  errorText: fieldErrors['phone_number'],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: isSaving || isUploadingPhoto ? null : _submit,
                child: isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}