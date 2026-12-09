import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/api_client.dart';
import '../../../core/models/profile_model.dart';
import '../../../core/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/shared_widgets.dart';
import '../../auth/auth_provider.dart';
import '../../feedback/feedback_service.dart';
import '../../feedback/screens/report.dart';
import '../../feedback/screens/review.dart';
import '../../items/item_provider.dart';
import '../profile_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

typedef _ActivitySummary = ({int reviews, int reports});

class _ProfileScreenState extends State<ProfileScreen> {
  String? _loadedToken;
  Future<_ActivitySummary>? _activity;

  Future<void> _loadProfile(String token) async {
    final profileProvider = context.read<ProfileProvider>();
    final auth = context.read<AuthProvider>();
    final activity = _loadActivity(token);
    setState(() {
      _activity = activity;
    });
    await profileProvider.loadMyProfile(token);
    if (!mounted) return;
    if (profileProvider.isSessionExpired) {
      await auth.expireSession();
      profileProvider.clear();
    }
  }

  Future<_ActivitySummary> _loadActivity(String token) async {
    final service = FeedbackService(apiClient: context.read<ApiClient>());
    final results = await Future.wait([
      service.fetchReviews(token: token, mine: true),
      service.fetchMyReports(token: token),
    ]);
    return (reviews: results[0].length, reports: results[1].length);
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

    return Scaffold(
      body: SafeArea(child: _buildBody(context, auth, profileProvider)),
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
            subtitle:
                profileProvider.errorMessage ??
                'Terjadi kesalahan saat mengambil data profil.',
            actionLabel: 'Coba Lagi',
            onAction: () => _loadProfile(auth.token!),
          ),
        ),
      );
    }

    final ownedItems = context
        .watch<ItemProvider>()
        .allItems
        .where((item) => item.ownerUsername == profile.username)
        .length;

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => _loadProfile(auth.token!),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          _ProfileHeaderCard(
            profile: profile,
            onEdit: () => _showProfileForm(context, profile),
          ),
          const SizedBox(height: 24),
          const _GroupTitle('Ringkasan akun', large: true),
          const SizedBox(height: 10),
          FutureBuilder<_ActivitySummary>(
            future: _activity,
            builder: (context, state) {
              final summary = state.data;
              final loading = state.connectionState == ConnectionState.waiting;
              String show(int? value) =>
                  loading ? '…' : (value == null ? '-' : '$value');
              return _StatsCard(
                stats: [
                  (value: '$ownedItems', label: 'Barang'),
                  (value: show(summary?.reviews), label: 'Ulasan'),
                  (value: show(summary?.reports), label: 'Laporan'),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          _BioCallout(
            bio: profile.bio,
            onTap: () => _showProfileForm(context, profile),
          ),
          const SizedBox(height: 24),
          const _GroupTitle('AKUN'),
          const SizedBox(height: 8),
          _MenuTile(
            icon: Icons.badge_outlined,
            title: 'Data diri',
            subtitle: _contactSummary(profile),
            onTap: () => _showProfileForm(context, profile),
          ),
          const SizedBox(height: 8),
          _MenuTile(
            icon: Icons.photo_camera_outlined,
            title: 'Foto profil',
            subtitle: profile.hasProfilePicture
                ? 'Ganti atau hapus foto profil'
                : 'Tambahkan foto profil',
            onTap: () => _showProfileForm(context, profile),
          ),
          const SizedBox(height: 20),
          const _GroupTitle('AKTIVITAS'),
          const SizedBox(height: 8),
          _MenuTile(
            icon: Icons.star_outline_rounded,
            title: 'Ulasan Saya',
            subtitle: 'Beri rating untuk sewa yang sudah selesai',
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const ReviewPage())),
          ),
          const SizedBox(height: 8),
          _MenuTile(
            icon: Icons.flag_outlined,
            title: 'Laporan Saya',
            subtitle: 'Laporkan masalah barang atau pengguna',
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const ReportPage())),
          ),
          const SizedBox(height: 20),
          const _GroupTitle('LAINNYA'),
          const SizedBox(height: 8),
          _MenuTile(
            icon: Icons.logout_rounded,
            title: 'Keluar',
            subtitle: 'Keluar dari akun ini',
            danger: true,
            onTap: _logout,
          ),
        ],
      ),
    );
  }

  static String _contactSummary(Profile profile) {
    final parts = [
      if (profile.phoneNumber != null) profile.phoneNumber!,
      if (profile.location.isNotEmpty) profile.location,
    ];
    return parts.isEmpty
        ? 'Atur nomor telepon, lokasi, dan bio'
        : parts.join(' · ');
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
}

String _formatJoinDate(DateTime? date) {
  if (date == null) return '';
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
  return '${months[local.month - 1]} ${local.year}';
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({required this.profile, required this.onEdit});

  final Profile profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final joined = _formatJoinDate(profile.createdAt);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: _ProfileAvatar(profile: profile, radius: 28),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.onPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile.location.isEmpty
                          ? 'Pengguna Sewalayan'
                          : profile.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.onPrimaryMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Ubah Profil',
                onPressed: onEdit,
                icon: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.onPrimary,
                  size: 20,
                ),
              ),
            ],
          ),
          if (joined.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Bergabung sejak $joined',
                style: const TextStyle(
                  color: AppColors.onPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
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
      onBackgroundImageError: pictureUrl == null
          ? null
          : (error, stackTrace) {},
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

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text, {this.large = false});

  final String text;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: large ? AppColors.textPrimary : AppColors.textSecondary,
        fontSize: large ? 16 : 11,
        fontWeight: FontWeight.w700,
        letterSpacing: large ? 0 : 0.6,
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.stats});

  final List<({String value, String label})> stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          for (final stat in stats)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stat.value,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stat.label,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _BioCallout extends StatelessWidget {
  const _BioCallout({required this.bio, required this.onTap});

  final String bio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasBio = bio.trim().isNotEmpty;
    return Material(
      color: AppColors.surfaceSoft,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(
                Icons.auto_awesome_outlined,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  hasBio ? bio : 'Lengkapi bio supaya penyewa lebih percaya',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.textPrimary;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: color,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: color),
            ],
          ),
        ),
      ),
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
    _phoneController = TextEditingController(
      text: widget.profile.phoneNumber ?? '',
    );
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
                          icon: const Icon(
                            Icons.photo_camera_outlined,
                            size: 18,
                          ),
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
