import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/animated_widgets.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../shared/providers/router_provider.dart';
import '../providers/auth_controller.dart';
import '../../../../core/network/network_info.dart';

/// Registration page with beautiful animations
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  int _currentStep = 0;
  bool _listenerSetup = false;

  @override
  void initState() {
    super.initState();
  }

  void _setupAuthListener() {
    if (_listenerSetup) return;
    _listenerSetup = true;

    ref.listenManual(authControllerProvider, (previous, next) {
      if (!mounted) return;

      switch (next) {
        case AuthRegistered(:final message):
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                message ?? 'Registration successful. Please login.',
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          );
          context.go(RoutePaths.login);
          break;
        case AuthAuthenticated():
          context.go(RoutePaths.home);
          break;
        case AuthError(:final message):
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
          break;
        case AuthLoading():
          // Already showing loading state
          break;
        case AuthInitial():
        case AuthUnauthenticated():
          setState(() => _isLoading = false);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_formKey.currentState?.validate() ?? false) {
      // Check network connectivity first and show a friendly UI warning if offline
      final networkInfo = NetworkInfoImpl();
      final connected = await networkInfo.isConnected;

      if (!connected) {
        _showNoConnectionWarning();
        return;
      }

      setState(() => _isLoading = true);

      try {
        // Call backend API for registration
        // State changes will be handled by the listener in _setupAuthListener()
        await ref
            .read(authControllerProvider.notifier)
            .register(
              name: _nameController.text.trim(),
              email: _emailController.text.trim(),
              password: _passwordController.text,
            );
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Registration error: $e'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  void _showNoConnectionWarning() {
    final theme = Theme.of(context);

    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.orange.shade700,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      content: Row(
        children: [
          Icon(Icons.wifi_off, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No internet connection',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Please check your connection and try again.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () async {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              setState(() => _isLoading = false);
            },
            child: Text(
              'OK',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.95)),
            ),
          ),
        ],
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  @override
  Widget build(BuildContext context) {
    // Setup listener setelah ref tersedia
    _setupAuthListener();

    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              theme.colorScheme.secondary.withValues(alpha: 0.1),
              theme.colorScheme.surface,
              theme.colorScheme.primary.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.spacing24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Back button
                    SlideInAnimation.fromLeft(
                      delay: const Duration(milliseconds: 100),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: BouncingWidget(
                          onTap: () => context.go(RoutePaths.login),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.arrow_back_ios_new,
                              color: theme.colorScheme.onSurface,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacing24),

                    // App Logo/Title with animation
                    ScaleInAnimation(
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.elasticOut,
                      child: Hero(
                        tag: 'app_logo',
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                theme.colorScheme.primary.withValues(
                                  alpha: 0.2,
                                ),
                                theme.colorScheme.secondary.withValues(
                                  alpha: 0.2,
                                ),
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: theme.colorScheme.primary.withValues(
                                  alpha: 0.2,
                                ),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.person_add_outlined,
                            size: 60,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacing16),

                    // Title
                    SlideInAnimation.fromBottom(
                      delay: const Duration(milliseconds: 200),
                      child: Text(
                        'Create Account',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacing8),

                    // Subtitle
                    SlideInAnimation.fromBottom(
                      delay: const Duration(milliseconds: 300),
                      child: Text(
                        'Join us and start your journey',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacing32),

                    // Progress indicator
                    SlideInAnimation.fromBottom(
                      delay: const Duration(milliseconds: 350),
                      child: _buildProgressIndicator(theme),
                    ),
                    const SizedBox(height: AppSizes.spacing32),

                    // Name Field
                    SlideInAnimation.fromLeft(
                      delay: const Duration(milliseconds: 400),
                      child: Focus(
                        onFocusChange: (hasFocus) {
                          if (hasFocus) setState(() => _currentStep = 0);
                        },
                        child: AppTextField(
                          controller: _nameController,
                          label: 'Full Name',
                          hint: 'Enter your full name',
                          prefixIcon: const Icon(Icons.person_outline),
                          keyboardType: TextInputType.name,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          validator: (value) =>
                              Validators.required(value, fieldName: 'Name'),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacing16),

                    // Email Field
                    SlideInAnimation.fromRight(
                      delay: const Duration(milliseconds: 500),
                      child: Focus(
                        onFocusChange: (hasFocus) {
                          if (hasFocus) setState(() => _currentStep = 1);
                        },
                        child: AppTextField(
                          controller: _emailController,
                          label: 'Email',
                          hint: 'Enter your email',
                          prefixIcon: const Icon(Icons.email_outlined),
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: Validators.email,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacing16),

                    // Password Field
                    SlideInAnimation.fromLeft(
                      delay: const Duration(milliseconds: 600),
                      child: Focus(
                        onFocusChange: (hasFocus) {
                          if (hasFocus) setState(() => _currentStep = 2);
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppPasswordField(
                              controller: _passwordController,
                              label: 'Password',
                              hint: 'Create a password',
                              textInputAction: TextInputAction.next,
                              validator: Validators.password,
                              onChanged: (_) => setState(() {}),
                            ),
                            const SizedBox(height: 8),
                            PasswordStrengthIndicator(
                              password: _passwordController.text,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Password must be at least 8 characters and include an uppercase letter, a lowercase letter, and a number.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacing16),

                    // Confirm Password Field
                    SlideInAnimation.fromRight(
                      delay: const Duration(milliseconds: 700),
                      child: Focus(
                        onFocusChange: (hasFocus) {
                          if (hasFocus) setState(() => _currentStep = 3);
                        },
                        child: AppPasswordField(
                          controller: _confirmPasswordController,
                          label: 'Confirm Password',
                          hint: 'Confirm your password',
                          textInputAction: TextInputAction.done,
                          validator: (value) => Validators.confirmPassword(
                            value,
                            _passwordController.text,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacing32),

                    // Register Button
                    SlideInAnimation.fromBottom(
                      delay: const Duration(milliseconds: 800),
                      child: _AnimatedGradientButton(
                        onPressed: _isLoading ? null : _handleRegister,
                        isLoading: _isLoading,
                        label: 'Create Account',
                        gradientColors: [
                          theme.colorScheme.primary,
                          theme.colorScheme.secondary,
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacing24),

                    // Terms and conditions
                    SlideInAnimation.fromBottom(
                      delay: const Duration(milliseconds: 850),
                      child: Text.rich(
                        TextSpan(
                          text: 'By signing up, you agree to our ',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          children: [
                            TextSpan(
                              text: 'Terms of Service',
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(text: ' and '),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacing24),

                    // Login Link
                    SlideInAnimation.fromBottom(
                      delay: const Duration(milliseconds: 900),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: theme.textTheme.bodyMedium,
                          ),
                          BouncingWidget(
                            onTap: () => context.go(RoutePaths.login),
                            child: Text(
                              'Sign In',
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        final isActive = index <= _currentStep;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 24 : 12,
          height: 4,
          decoration: BoxDecoration(
            color: isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}

/// Animated gradient button
class _AnimatedGradientButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final bool isLoading;
  final String label;
  final List<Color> gradientColors;

  const _AnimatedGradientButton({
    required this.onPressed,
    required this.isLoading,
    required this.label,
    required this.gradientColors,
  });

  @override
  State<_AnimatedGradientButton> createState() =>
      _AnimatedGradientButtonState();
}

class _AnimatedGradientButtonState extends State<_AnimatedGradientButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onPressed?.call();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: AppSizes.buttonHeightLarge,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.isLoading
                  ? [Colors.grey, Colors.grey.shade400]
                  : widget.gradientColors,
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: widget.isLoading
                ? []
                : [
                    BoxShadow(
                      color: widget.gradientColors.first.withValues(alpha: 0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
          ),
          child: Center(
            child: widget.isLoading
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Creating account...',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_forward,
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
