import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/domain_service.dart';
import 'domain_registration_screen.dart';

class DomainSearchScreen extends StatefulWidget {
  const DomainSearchScreen({super.key});

  @override
  State<DomainSearchScreen> createState() => _DomainSearchScreenState();
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 120,
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 32, color: colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DomainSearchScreenState extends State<DomainSearchScreen> {
  final _searchController = TextEditingController();
  bool _isSearching = false;
  String? _searchResult;

  Future<void> _searchDomain() async {
    if (_searchController.text.isEmpty) return;

    setState(() {
      _isSearching = true;
      _searchResult = null;
    });

    try {
      final domainService = Provider.of<DomainService>(context, listen: false);
      final isAvailable = await domainService.checkDomainAvailability(
        _searchController.text,
      );

      setState(() {
        _searchResult = isAvailable
            ? '✅ Domain is available!'
            : '❌ Domain is already taken';
      });
    } catch (e) {
      setState(() {
        _searchResult = '❌ Error checking domain availability';
      });
    } finally {
      setState(() {
        _isSearching = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search .KE Domain'),
        backgroundColor: colorScheme.surface,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.surface,
              colorScheme.surface,
              colorScheme.primaryContainer.withOpacity(0.1),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Find Your Perfect\n.KE Domain',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Start your online presence with a .KE domain',
                style: TextStyle(
                  fontSize: 16,
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 32),
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Enter domain name (e.g., mybusiness.ke)',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.arrow_forward),
                            onPressed: _searchDomain,
                          ),
                        ),
                        onSubmitted: (_) => _searchDomain(),
                      ),
                      if (_isSearching || _searchResult != null)
                        const SizedBox(height: 24),
                      if (_isSearching)
                        const CircularProgressIndicator()
                      else if (_searchResult != null)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _searchResult!.contains('✅')
                                ? colorScheme.primaryContainer
                                : colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: InkWell(
                            onTap: _searchResult!.contains('✅')
                                ? () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            DomainRegistrationScreen(
                                          domain: _searchController.text,
                                        ),
                                      ),
                                    );
                                  }
                                : null,
                            child: Row(
                              children: [
                                Icon(
                                  _searchResult!.contains('✅')
                                      ? Icons.check_circle
                                      : Icons.error,
                                  color: _searchResult!.contains('✅')
                                      ? colorScheme.primary
                                      : colorScheme.error,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _searchResult!,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: _searchResult!.contains('✅')
                                          ? colorScheme.primary
                                          : colorScheme.error,
                                    ),
                                  ),
                                ),
                                if (_searchResult!.contains('✅'))
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    size: 16,
                                    color: colorScheme.primary,
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: const [
                    SizedBox(width: 16),
                    _FeatureCard(
                      icon: Icons.speed,
                      title: 'Fast Search',
                      description: 'Instant domain lookup',
                    ),
                    SizedBox(width: 16),
                    _FeatureCard(
                      icon: Icons.security,
                      title: 'Secure',
                      description: 'Safe registration process',
                    ),
                    SizedBox(width: 16),
                    _FeatureCard(
                      icon: Icons.support_agent,
                      title: '24/7 Support',
                      description: 'Always here to help',
                    ),
                    SizedBox(width: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
