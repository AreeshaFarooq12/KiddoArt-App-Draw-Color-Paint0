import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../app_state.dart';
import '../services/db_service.dart';
import 'main_shell.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _hide = true;
  bool _signup = false;
  bool _busy = false;

  void _msg(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  void _openApp() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
    );
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final email = _email.text.trim();
      final pass = _pass.text;
      if (_signup) {
        final res = await DbService.signUp(_name.text.trim(), email, pass);
        if (res.session == null) {
          // Email confirmation ON hai
          if (!mounted) return;
          _msg('Account ban gaya! Email check karo aur confirm karke login karo.');
          setState(() => _signup = false);
          return;
        }
      } else {
        await DbService.signIn(email, pass);
      }
      await DbService.loadAll();
      if (!mounted) return;
      _openApp();
    } on AuthException catch (e) {
      if (mounted) _msg(e.message);
    } catch (e) {
      if (mounted) _msg('Something went wrong. Check your internet.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgot() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      _msg('Pehle apna email likho, phir Forgot password dabao.');
      return;
    }
    try {
      await DbService.sendPasswordReset(email);
      if (mounted) _msg('Password reset email bhej di gayi.');
    } on AuthException catch (e) {
      if (mounted) _msg(e.message);
    } catch (_) {
      if (mounted) _msg('Could not send email.');
    }
  }

  void _guest() {
    AppState.reset();
    _openApp();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(
                children: [
                  Image.asset('assets/images/logo_tile.png', height: 190),
                  const SizedBox(height: 6),
                  const Text('Draw • Color • Learn • Play'),
                  const SizedBox(height: 28),
                  Text(_signup ? 'Create Account' : 'Welcome Back',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  if (_signup) ...[
                    TextFormField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Your name',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter your name'
                          : null,
                    ),
                    const SizedBox(height: 14),
                  ],
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || !v.contains('@')) {
                        return 'Enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _pass,
                    obscureText: _hide,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _hide = !_hide),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'Minimum 6 characters'
                        : null,
                  ),
                  if (!_signup)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _forgot,
                        child: const Text('Forgot password?'),
                      ),
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5))
                          : Text(_signup ? 'Sign Up' : 'Login',
                              style: const TextStyle(fontSize: 18)),
                    ),
                  ),
                  TextButton(
                    onPressed: _busy ? null : () => setState(() => _signup = !_signup),
                    child: Text(_signup
                        ? 'Already have an account? Login'
                        : "New here? Create account"),
                  ),
                  TextButton(
                    onPressed: _busy ? null : _guest,
                    child: const Text('Continue as guest (data save nahi hoga)'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
