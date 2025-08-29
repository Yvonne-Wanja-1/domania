import 'package:flutter/material.dart';
import '../services/domain_service.dart';
import 'package:intl/intl.dart';

class DomainDashboardScreen extends StatefulWidget {
  const DomainDashboardScreen({super.key});

  @override
  State<DomainDashboardScreen> createState() => _DomainDashboardScreenState();
}

class _DomainDashboardScreenState extends State<DomainDashboardScreen> {
  final DomainService _domainService = DomainService();
  List<Map<String, dynamic>> _domains = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDomains();
  }

  Future<void> _loadDomains() async {
    try {
      // TODO: Get actual user ID from authentication service
      final domains = await _domainService.getUserDomains('user123');
      if (mounted) {
        setState(() {
          _domains = domains;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading domains: $e')));
      }
    }
  }

  String _formatDate(String dateString) {
    final date = DateTime.parse(dateString);
    return DateFormat('MMM d, yyyy').format(date);
  }

  Widget _buildDomainCard(Map<String, dynamic> domain) {
    final expiryDate = _formatDate(domain['expiryDate']);
    final isExpiringSoon =
        DateTime.parse(
          domain['expiryDate'],
        ).difference(DateTime.now()).inDays <=
        30;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: ListTile(
        title: Text(
          domain['name'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              'Expires: $expiryDate',
              style: TextStyle(color: isExpiringSoon ? Colors.red : null),
            ),
            const SizedBox(height: 4),
            Text('Registrar: ${domain['registrar']}'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'email', child: Text('Configure Email')),
            const PopupMenuItem(value: 'dns', child: Text('Manage DNS')),
            const PopupMenuItem(value: 'renew', child: Text('Renew Domain')),
          ],
          onSelected: (value) {
            // TODO: Implement actions
            switch (value) {
              case 'email':
                _configureEmail(domain);
                break;
              case 'dns':
                _manageDNS(domain);
                break;
              case 'renew':
                _renewDomain(domain);
                break;
            }
          },
        ),
      ),
    );
  }

  void _configureEmail(Map<String, dynamic> domain) {
    // TODO: Implement email configuration
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configure Email'),
        content: const Text('Email configuration coming soon...'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _manageDNS(Map<String, dynamic> domain) {
    // TODO: Implement DNS management
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Manage DNS'),
        content: const Text('DNS management coming soon...'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _renewDomain(Map<String, dynamic> domain) {
    // TODO: Implement domain renewal
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renew Domain'),
        content: const Text('Domain renewal coming soon...'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Domains'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadDomains),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _domains.isEmpty
          ? const Center(
              child: Text(
                'No domains found. Search and register your first domain!',
              ),
            )
          : ListView.builder(
              itemCount: _domains.length,
              itemBuilder: (context, index) =>
                  _buildDomainCard(_domains[index]),
            ),
    );
  }
}
