// SPDX-FileCopyrightText: 2025-2026 Open Mobile Platform LLC <community@omp.ru>
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/material.dart';
import 'package:smb_connect_example/main.dart';
import 'package:smb_connect_example/test_config.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController _hostController;
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  late TextEditingController _domainController;
  late TextEditingController _folderPathController;
  late TextEditingController _filePathController;

  @override
  void initState() {
    super.initState();
    _hostController = TextEditingController(text: smbTestConfig.hostAddr);
    _usernameController = TextEditingController(text: smbTestConfig.hostUsername);
    _passwordController = TextEditingController(text: smbTestConfig.password);
    _domainController = TextEditingController(text: smbTestConfig.domain);
    _folderPathController = TextEditingController(text: smbTestConfig.testFolderPath);
    _filePathController = TextEditingController(text: smbTestConfig.testFilePath);
  }

  @override
  void dispose() {
    _hostController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _domainController.dispose();
    _folderPathController.dispose();
    _filePathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _hostController,
                decoration: const InputDecoration(labelText: 'Host Address'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _domainController,
                decoration: const InputDecoration(labelText: 'Domain (optional)'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _folderPathController,
                decoration: const InputDecoration(labelText: 'Test Folder Path'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _filePathController,
                decoration: const InputDecoration(labelText: 'Test File Path'),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  smbTestConfig
                    ..hostAddr = _hostController.text
                    ..hostUsername = _usernameController.text
                    ..password = _passwordController.text
                    ..domain = _domainController.text
                    ..testFolderPath = _folderPathController.text
                    ..testFilePath = _filePathController.text;

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const MyApp()),
                  );
                },
                child: const Text('Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
