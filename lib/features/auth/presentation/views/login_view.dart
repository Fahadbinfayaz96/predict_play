import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:predict_play/features/auth/logic/blocs/auths/login_bloc/login_bloc_bloc.dart';
import 'package:predict_play/features/auth/logic/blocs/auths/login_bloc/login_bloc_event.dart';
import 'package:predict_play/presentation/widgets/app_colors.dart';
import 'package:predict_play/features/dashboard/presentation/views/dashboard_view.dart';
import 'package:predict_play/presentation/widgets/bottom_navigation_bar.dart';
import 'package:predict_play/presentation/widgets/button_widget.dart';
import 'package:predict_play/presentation/widgets/text_widget.dart';
import '../../logic/blocs/auths/login_bloc/login_bloc_state.dart';
import '../widgets/auth_text_fields.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView>
    with SingleTickerProviderStateMixin {
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
          ),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.deepPurple.withOpacity(0.8),
              AppColors.deepPurple,
              Colors.black,
            ],
            stops: const [0.1, 0.5, 0.9],
          ),
        ),
        child: BlocListener<LoginBloc, LoginState>(
          listener: (context, state) {
            if (state is LoginSucessfullState) {
              final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => MainNavigationView(userId: userId),
                ),
                (Route route) => route.isFirst,
              );
            } else if (state is LoginErrorState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Login failed. Please check your credentials.'),
                  backgroundColor: Colors.redAccent,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            }
          },
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 80),
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              AppColors.white.withOpacity(0.2),
                              AppColors.white.withOpacity(0.05),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(
                            color: AppColors.white.withOpacity(0.2),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          Icons.sports_esports,
                          size: 50,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Text(
                        "PREDICT PLAY",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Text(
                        "Your Sports Prediction Hub",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            children: [
                              TextWidget(
                                text: "Welcome Back!",
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.deepPurple,
                              ),
                              const SizedBox(height: 8),
                              TextWidget(
                                text: "Sign in to continue your predictions",
                                textAlign: TextAlign.center,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(height: 24),

                              AuthTextField(
                                controller: emailCtrl,
                                hint: "Email Address",
                              ),
                              const SizedBox(height: 16),

                              AuthTextField(
                                controller: passCtrl,
                                hint: "Password",
                                isPassword: true,
                              ),
                              const SizedBox(height: 16),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Checkbox(
                                        value: true,
                                        onChanged: (value) {},
                                        activeColor: AppColors.deepPurple,
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      TextWidget(
                                        text: "Remember me",
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ],
                                  ),
                                  TextButton(
                                    onPressed: () {},
                                    child: TextWidget(
                                      text: "Forgot Password?",
                                      fontSize: 14,
                                      color: AppColors.deepPurple,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),

                              buttonWidget(
                                context: context,
                                buttonWidth: double.infinity,
                                buttonHeight: 50,
                                btnText: "LOGIN",
                                color: AppColors.deepPurple,
                                shadowColor: AppColors.shadowDeepPurple,
                                fontSize: 16,
                                radius: 12,
                                onPress: () {
                                  BlocProvider.of<LoginBloc>(context).add(
                                    LoginWithEmailPasswordEvent(
                                      email: emailCtrl.text,
                                      password: passCtrl.text,
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 24),

                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: AppColors.greyShade300,
                                      thickness: 1,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    child: TextWidget(
                                      text: "Or continue with",
                                      fontSize: 12,
                                      color: AppColors.grey,
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      color: AppColors.greyShade300,
                                      thickness: 1,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),

                              OutlinedButton.icon(
                                icon: Icon(
                                  Icons.g_mobiledata,
                                  color: AppColors.red,
                                  size: 30,
                                ),
                                label: TextWidget(text: "Google", fontSize: 14),
                                onPressed: () {},
                              ),
                              const SizedBox(height: 24),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  TextWidget(
                                    text: "Don't have an account? ",
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                  GestureDetector(
                                    onTap: () {},
                                    child: TextWidget(
                                      text: "Sign Up",
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.deepPurple,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
