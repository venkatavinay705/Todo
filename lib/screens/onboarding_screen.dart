import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'package:lottie/lottie.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _pageIndex = 0;
  final _controller = PageController();
  final List<Map<String, String>> _pages = [
    {
      'title': 'Smart To-Do',
      'desc': 'Organize and prioritize all your activities in one place.',
      'lottie': 'assets/lottie/todo.json',
    },
    {
      'title': 'Cloud Sync',
      'desc': 'Tasks sync instantly with the cloud & are always backed up.',
      'lottie': 'assets/lottie/cloud.json',
    },
    {
      'title': 'Stay Notified',
      'desc': 'Never miss a deadline with reminders and notifications!',
      'lottie': 'assets/lottie/notify.json',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _pageIndex = i),
                itemCount: _pages.length,
                itemBuilder: (_, i) {
                  final pg = _pages[i];
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Lottie.asset(pg['lottie']!, height: 240),
                      Text(pg['title']!, style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32.0),
                        child: Text(pg['desc']!,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                    ],
                  );
                },
              ),
            ),
            Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (i) => _dot(i == _pageIndex))
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _pageIndex == 2
                      ? () => Navigator.of(context).pushReplacement(MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ))
                      : () => _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeIn),
                  child: Text(_pageIndex == 2 ? 'Get Started' : 'Next'),
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(bool selected) => Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: selected ? 12 : 8,
      height: selected ? 12 : 8,
      decoration: BoxDecoration(
        color: selected ? Theme.of(context).colorScheme.primary : Colors.grey,
        shape: BoxShape.circle,
      ),
    );
}
