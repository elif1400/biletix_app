import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/services/firebase_auth_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../main_wrapper.dart';

// EKRAN 1: Karşılama Ekranı
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _isLoading = false;

  void _goHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainWrapper()),
      (_) => false,
    );
  }

  Future<void> _handleGoogleSignIn() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    final result = await authService.signInWithGoogle();
    if (!mounted) return;

    if (result.success) {
      if (result.user != null) {
        await appState.bindToFirebaseUser(result.user!);
      } else {
        await appState.applyDemoUser(
          name: 'Ahmet Yılmaz',
          email: 'ahmet.yilmaz@gmail.com',
        );
      }
      if (!mounted) return;
      if (result.message != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message!)),
        );
      }
      _goHome();
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Google ile giriş yapılamadı.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final firebaseReady = authService.isFirebaseReady;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              const Spacer(flex: 2),
              const BiletixxLogo(),
              const SizedBox(height: 12),
              const Text(
                'Konser, tiyatro ve sahne biletlerin tek dokunuşla cebinde.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: firebaseReady ? AppColors.successLight : AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      firebaseReady ? Icons.cloud_done_rounded : Icons.cloud_outlined,
                      size: 15,
                      color: firebaseReady ? AppColors.success : AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      firebaseReady ? 'Firebase Bulut Senkronizasyonu Aktif' : 'Yerel Demo Modu (Firebase Hazır)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: firebaseReady ? AppColors.success : AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(flex: 2),
              PrimaryButton(
                label: 'Giriş Yap',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ),
              ),
              const SizedBox(height: 12),
              SecondaryButton(
                label: 'Kayıt Ol',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: const [
                  Expanded(child: Divider(color: AppColors.border)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('ya da', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ),
                  Expanded(child: Divider(color: AppColors.border)),
                ],
              ),
              const SizedBox(height: 20),
              _SocialButton(
                label: _isLoading ? 'Google ile bağlanılıyor...' : 'Google ile Devam Et',
                icon: Icons.g_mobiledata_rounded,
                isLoading: _isLoading,
                onTap: _handleGoogleSignIn,
              ),
              const SizedBox(height: 10),
              _SocialButton(
                label: 'Misafir Olarak Devam Et',
                icon: Icons.person_outline_rounded,
                onTap: _goHome,
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Hesabın yok mu? ', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    ),
                    child: const Text(
                      'Kayıt Ol',
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// EKRAN 2: Hesap Oluştur
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_isLoading) return;
    if (_passwordCtrl.text != _confirmCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Şifreler birbiriyle eşleşmiyor.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final result = await authService.registerWithEmail(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
    );
    if (!mounted) return;

    if (result.success) {
      if (result.user != null) {
        await appState.bindToFirebaseUser(
          result.user!,
          initialName: _nameCtrl.text,
          initialPhone: _phoneCtrl.text,
        );
      } else {
        await appState.applyDemoUser(
          name: _nameCtrl.text,
          email: _emailCtrl.text,
          phone: _phoneCtrl.text,
        );
      }
      if (!mounted) return;
      if (result.message != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.message!)));
      }
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainWrapper()),
        (_) => false,
      );
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Kayıt işlemi başarısız.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _handleGoogleSignUp() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    final result = await authService.signInWithGoogle();
    if (!mounted) return;

    if (result.success) {
      if (result.user != null) {
        await appState.bindToFirebaseUser(result.user!);
      } else {
        await appState.applyDemoUser(
          name: 'Ahmet Yılmaz',
          email: 'ahmet.yilmaz@gmail.com',
        );
      }
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainWrapper()),
        (_) => false,
      );
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Google ile kayıt yapılamadı.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            children: [
              const BiletixxLogo(),
              const SizedBox(height: 20),
              const Text(
                'Hesap Oluştur',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 4),
              const Text(
                'Hemen yeni bir hesap oluşturun, biletleriniz bulutta saklansın',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 22),
              CustomInput(controller: _nameCtrl, hint: 'Ad Soyad', prefixIcon: Icons.person_outline_rounded),
              const SizedBox(height: 12),
              CustomInput(
                controller: _emailCtrl,
                hint: 'E-posta',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              CustomInput(
                controller: _phoneCtrl,
                hint: 'Telefon Numarası',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              CustomInput(
                controller: _passwordCtrl,
                hint: 'Şifre (en az 6 karakter)',
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
              ),
              const SizedBox(height: 12),
              CustomInput(
                controller: _confirmCtrl,
                hint: 'Şifre Tekrar',
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: _isLoading ? 'Kaydediliyor...' : 'Kayıt Ol',
                onPressed: _handleRegister,
              ),
              const SizedBox(height: 14),
              _SocialButton(
                label: 'Google ile Hızlı Kayıt Ol',
                icon: Icons.g_mobiledata_rounded,
                isLoading: _isLoading,
                onTap: _handleGoogleSignUp,
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Zaten hesabınız var mı? ', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  GestureDetector(
                    onTap: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    ),
                    child: const Text(
                      'Giriş Yap',
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// EKRAN 3: Giriş Yap
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _goHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainWrapper()),
      (_) => false,
    );
  }

  Future<void> _handleEmailLogin() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    final result = await authService.signInWithEmail(
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
    );
    if (!mounted) return;

    if (result.success) {
      if (result.user != null) {
        await appState.bindToFirebaseUser(result.user!);
      } else {
        await appState.applyDemoUser(
          name: appState.userName,
          email: _emailCtrl.text.trim(),
        );
      }
      if (!mounted) return;
      if (result.message != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.message!)));
      }
      _goHome();
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Giriş başarısız.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _handleGoogleLogin() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    final result = await authService.signInWithGoogle();
    if (!mounted) return;

    if (result.success) {
      if (result.user != null) {
        await appState.bindToFirebaseUser(result.user!);
      } else {
        await appState.applyDemoUser(
          name: 'Ahmet Yılmaz',
          email: 'ahmet.yilmaz@gmail.com',
        );
      }
      if (!mounted) return;
      if (result.message != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.message!)));
      }
      _goHome();
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Google ile giriş yapılamadı.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _handleResetPassword() async {
    final result = await authService.sendPasswordReset(_emailCtrl.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message ?? ''),
        backgroundColor: result.success ? AppColors.success : AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            children: [
              const BiletixxLogo(),
              const SizedBox(height: 20),
              const Text(
                'Giriş Yap',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 4),
              const Text(
                'Hesabınıza erişmek için giriş yapın',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              CustomInput(
                controller: _emailCtrl,
                hint: 'E-posta adresiniz',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              CustomInput(
                controller: _passwordCtrl,
                hint: 'Şifre',
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _handleResetPassword,
                  child: const Text(
                    'Şifremi Unuttum',
                    style: TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              PrimaryButton(
                label: _isLoading ? 'Giriş yapılıyor...' : 'Giriş Yap',
                onPressed: _handleEmailLogin,
              ),
              const SizedBox(height: 22),
              Row(
                children: const [
                  Expanded(child: Divider(color: AppColors.border)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('veya', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ),
                  Expanded(child: Divider(color: AppColors.border)),
                ],
              ),
              const SizedBox(height: 18),
              _SocialButton(
                label: _isLoading ? 'Google ile bağlanılıyor...' : 'Google ile Giriş Yap',
                icon: Icons.g_mobiledata_rounded,
                isLoading: _isLoading,
                onTap: _handleGoogleLogin,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Hesabınız yok mu? ', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  GestureDetector(
                    onTap: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    ),
                    child: const Text(
                      'Kayıt Ol',
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isLoading;

  const _SocialButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
              )
            else
              Icon(icon, size: 24, color: AppColors.textPrimary),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
