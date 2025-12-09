import 'package:flutter/material.dart';
import 'package:anjay1/beranda.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Golden Neon Login',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(brightness: Brightness.light, useMaterial3: true),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0E1A2B),
        useMaterial3: true,
      ),
      home: const GoldenNeonLoginPage(),
    );
  }
}

class GoldenNeonLoginPage extends StatefulWidget {
  const GoldenNeonLoginPage({super.key});

  @override
  State<GoldenNeonLoginPage> createState() => _GoldenNeonLoginPageState();
}

class _GoldenNeonLoginPageState extends State<GoldenNeonLoginPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passController = TextEditingController();

  bool _obscure = true;

  late AnimationController _anim;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeIn);
    _anim.forward();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // BACKGROUND ANIMATED GOLD GLARE
          Positioned.fill(child: AnimatedGoldBackground()),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Center(
              child: SingleChildScrollView(
                child: FadeTransition(
                  opacity: _fade,
                  child: Column(
                    children: [
                      Text(
                        "Welcome Back!",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: Colors.amberAccent[200],
                          shadows: [
                            Shadow(
                              color: Colors.amberAccent.withOpacity(0.7),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Silakan login untuk melanjutkan",
                        style: TextStyle(color: Colors.amber[100]),
                      ),
                      const SizedBox(height: 40),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          color: isDark
                              ? Colors.black.withOpacity(0.3)
                              : Colors.white.withOpacity(0.1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.amber.withOpacity(0.5),
                              blurRadius: 30,
                              offset: const Offset(-10, -10),
                            ),
                            BoxShadow(
                              color: Colors.amberAccent.withOpacity(0.5),
                              blurRadius: 30,
                              offset: const Offset(10, 10),
                            ),
                          ],
                          border: Border.all(
                            color: Colors.amber.withOpacity(0.3),
                            width: 2,
                          ),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              SizedBox(
                                height: 120,
                                child: Image.asset(
                                  isDark
                                      ? "assets/images/upgrisdark.png"
                                      : "assets/images/upgrislight.png",
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(height: 25),
                              _buildNeonField(
                                controller: emailController,
                                icon: Icons.email_rounded,
                                label: "Email",
                                isDark: isDark,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Email wajib diisi";
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 18),
                              _buildNeonField(
                                controller: passController,
                                icon: Icons.lock_rounded,
                                label: "Password",
                                isDark: isDark,
                                obscure: _obscure,
                                suffix: IconButton(
                                  icon: Icon(
                                    _obscure
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: Colors.amber[200],
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscure = !_obscure;
                                    });
                                  },
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Password wajib diisi";
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 30),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (_formKey.currentState!.validate()) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => Halaman_Utama(),
                                        ),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    backgroundColor: Colors.amberAccent,
                                    foregroundColor: Colors.black,
                                    elevation: 12,
                                    shadowColor: Colors.amberAccent.withOpacity(
                                      0.7,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  child: const Text(
                                    "LOGIN",
                                    style: TextStyle(
                                      fontSize: 18,
                                      letterSpacing: 1.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                "Lupa Password?",
                                style: TextStyle(
                                  color: Colors.amber,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                      color: Colors.amberAccent.withOpacity(
                                        0.8,
                                      ),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNeonField({
    required TextEditingController controller,
    required IconData icon,
    required String label,
    required bool isDark,
    bool obscure = false,
    Widget? suffix,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          width: 1.8,
          color: Colors.amberAccent.withOpacity(0.8),
        ),
        boxShadow: [
          BoxShadow(color: Colors.amberAccent.withOpacity(0.4), blurRadius: 12),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        style: const TextStyle(color: Colors.white),
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white, letterSpacing: 1.2),
          prefixIcon: Icon(icon, color: Colors.amberAccent),
          suffixIcon: suffix,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}

// Widget animasi background shimmer gold
class AnimatedGoldBackground extends StatefulWidget {
  @override
  _AnimatedGoldBackgroundState createState() => _AnimatedGoldBackgroundState();
}

class _AnimatedGoldBackgroundState extends State<AnimatedGoldBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Alignment> _alignmentAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _alignmentAnim = AlignmentTween(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _alignmentAnim,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.amber.withOpacity(0.3),
                Colors.yellow.withOpacity(0.2),
              ],
              begin: _alignmentAnim.value,
              end: Alignment.center,
            ),
          ),
        );
      },
    );
  }
}
