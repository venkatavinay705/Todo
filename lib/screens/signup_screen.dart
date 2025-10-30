import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/validators.dart';
import 'profile_setup_screen.dart';
import 'login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();
  final nameCtrl = TextEditingController();
  bool hidePass = true;
  bool hideConfirm = true;

  Future<void> _submit(BuildContext ctx, AuthProvider auth) async {
    if (!_formKey.currentState!.validate()) return;
    await auth.signUp(emailCtrl.text.trim(), passCtrl.text.trim());
    if (auth.user != null) {
      // After signup, force the user to set up profile if displayName is null
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ProfileSetupScreen()),
      );
    } else if (auth.error != null) {
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(auth.error!)));
    }
  }

  Future<void> _google(BuildContext ctx, AuthProvider auth) async {
    await auth.signInWithGoogle();
    if (auth.user != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ProfileSetupScreen()),
      );
    } else if (auth.error != null) {
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(auth.error!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Create Account', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 20),
            Form(
              key: _formKey,
              child: Column(children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                  validator: Validators.name,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: Validators.email,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: passCtrl,
                  obscureText: hidePass,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    suffixIcon: IconButton(
                      icon: Icon(hidePass ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => hidePass = !hidePass),
                    ),
                  ),
                  validator: Validators.password,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: confirmCtrl,
                  obscureText: hideConfirm,
                  decoration: InputDecoration(
                    labelText: 'Confirm Password',
                    suffixIcon: IconButton(
                      icon: Icon(hideConfirm ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => hideConfirm = !hideConfirm),
                    ),
                  ),
                  validator: (val) {
                    if (val != passCtrl.text) return 'Passwords do not match';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: auth.isLoading ? null : () => _submit(context, auth),
                    child: auth.isLoading ? const CircularProgressIndicator() : const Text('Sign Up'),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.login),
                    label: const Text('Sign up with Google'),
                    onPressed: auth.isLoading ? null : () => _google(context, auth),
                  ),
                ),
                const SizedBox(height: 22),
                TextButton(
                  child: const Text('Already have an account? Login'),
                  onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const LoginScreen())),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
