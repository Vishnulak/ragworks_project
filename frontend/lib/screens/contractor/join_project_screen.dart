import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/project_provider.dart';

class JoinProjectScreen extends StatefulWidget {
  const JoinProjectScreen({Key? key}) : super(key: key);

  @override
  State<JoinProjectScreen> createState() => _JoinProjectScreenState();
}

class _JoinProjectScreenState extends State<JoinProjectScreen> {
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _joinProject() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final projectProvider = Provider.of<ProjectProvider>(context, listen: false);

      final success = await projectProvider.joinProject(
        projectCode: _codeController.text.trim(),
        contractorId: authProvider.user!.userId,
      );

      if (success && mounted) {
        Navigator.of(context).pushReplacementNamed('/contractor-dashboard');
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(projectProvider.error ?? 'Failed to join project')),
        );
      }
    }
  }

  void _logout() {
    context.read<AuthProvider>().logout();
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Join Project'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Welcome, ${user?.name ?? 'Contractor'}!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Please enter the Project Code provided by the Homeowner to access the dashboard.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _codeController,
                  decoration: InputDecoration(
                    labelText: 'Project Code (e.g., proj_...)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.business_center),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a project code';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                Consumer<ProjectProvider>(
                  builder: (context, projectProvider, child) {
                    return SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: projectProvider.isLoading ? null : _joinProject,
                        child: projectProvider.isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text('Join Project'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
