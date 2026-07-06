// SPDX-FileCopyrightText: 2025-2026 Open Mobile Platform LLC <community@omp.ru>
// SPDX-License-Identifier: Apache-2.0

import 'dart:typed_data';
import 'dart:convert';
import 'test_config.dart';
import 'package:flutter/material.dart';
import 'package:smb_connect/smb_connect.dart';
import 'package:smb_connect_example/login_screen.dart';
import 'dart:io';

void main() => runApp(const MaterialApp(home: LoginScreen()));

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String? connectionStatus;
  String? _copyFileResult;
  String? _copyFileError;
  String? _filesResult;
  SmbConnect? connect;
  String? _filesError;
  bool _isCopyingFile = false;
  bool _isListingFiles = false;
  late TextEditingController bufferSizeController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    bufferSizeController = TextEditingController(text: "1024");
  }

  @override
  void dispose() {
    bufferSizeController.dispose();
    super.dispose();
  }

  Future<void> _connectToServer(DialectVersion maxDialect) async {
    setState(() {
      _resetStates();
      SmbConnect.connectAuth(
        maxDialect: maxDialect,
        host: smbTestConfig.hostAddr,
        username: smbTestConfig.hostUsername,
        password: smbTestConfig.password,
        domain: smbTestConfig.domain,
      ).then((conn) async {
        setState(() {
          connect = conn;
          connectionStatus = "Connected successfully!";
        });
        await _performActionsAfterConnect(conn);
      }).catchError((err) {
        setState(() {
          connectionStatus = "Connection failed: $err";
        });
        debugPrint("Connection failed: $err");
      });
    });
  }

  Future<void> _performActionsAfterConnect(SmbConnect smb) async {
    try {
      smb.configuration
          .setMaximumBufferSizeInKB(int.parse(bufferSizeController.text));
      await _listPublicFiles(smb);
      await _downloadSmbFile(smb);
    } catch (err) {
      setState(() {
        _filesError = "Error while performing file operations.\n$err";
        _isListingFiles = false;
        _filesResult = null;
      });
    }
  }

  Future<void> _listPublicFiles(SmbConnect smb) async {
    setState(() {
      _filesResult = null;
      _filesError = null;
      _isListingFiles = true;
    });

    try {
      final folder = await smb.file(smbTestConfig.testFolderPath);
      final files = await smb.listFiles(folder);

      setState(() {
        _filesResult = "Files in ${smbTestConfig.testFolderPath}: ${files.map((e) => e.path).join(", ")}";
        _isListingFiles = false;
      });
    } catch (e) {
      setState(() {
        _filesError = "Failed to list files: $e";
        _isListingFiles = false;
      });
      debugPrint("Failed to list files: $e");
    }
  }

  Future<SmbFile> _createAndFillFileBeforeReading(SmbConnect smb) async {
    try {
      final file = await smb.createFile(smbTestConfig.testFilePath);
      debugPrint("File exists: ${file.isExist}");
      final writer = await smb.openWrite(file);
      writer.add(utf8.encode(smbTestConfig.testFileContent));
      await writer.flush();
      await writer.close();
      debugPrint("File was changed successfully");
      return file;
    } catch (err) {
      debugPrint("Error in _createAndFillFileBeforeReading: $err");
      rethrow;
    }
  }

  Future<void> _deleteAfterReading(SmbConnect smb, SmbFile file) async {
    try {
      await smb.delete(file);
      debugPrint("File deleted successfully");
    } catch (e) {
      debugPrint("Failed to delete file: $e");
    }
  }

  Future<void> _downloadSmbFile(SmbConnect smb) async {
    setState(() {
      _copyFileResult = null;
      _copyFileError = null;
      _isCopyingFile = true;
    });
    final stopwatch = Stopwatch()..start();
    try {
      final folder = await smb.file(smbTestConfig.testFolderPath);
      final files = await smb.listFiles(folder);
      if (!files.map((e) => e.path).contains(smbTestConfig.testFilePath)) {
        setState(() {
          _copyFileResult = "There is no target file ${smbTestConfig.testFilePath} in the ${smbTestConfig.testFolderPath} folder";
          _isCopyingFile = false;
        });
        return;
      }

      SmbFile remoteFile = await smb.file(smbTestConfig.testFilePath);

      String destPath = "${Platform.environment['HOME']}/Documents/${remoteFile.name}";
      File localFile = File(destPath);

      Stream<List<int>> reader = await smb.openRead(remoteFile);
      IOSink writer = localFile.openWrite();

      debugPrint("Downloading ${remoteFile.name}...");
      await writer.addStream(reader);

      await writer.flush();
      await writer.close();
      stopwatch.stop();
      setState(() {
        _copyFileResult = "File path: ${smbTestConfig.testFilePath}\n"
            "File name: ${remoteFile.name}\n"
            "Downloaded in ${stopwatch.elapsed}\n";
        _isCopyingFile = false;
      });
      debugPrint("File ${remoteFile.name} is downloaded in ${stopwatch.elapsed}");
    } catch (e, stackTrace) {
      setState(() {
        _copyFileError = "Failed to copy file: $e\n"
            "Stack trace: ${stackTrace.toString().split('\n').take(3).join('\n')}";
        _isCopyingFile = false;
      });
      debugPrint("Failed to copy file: $e\n$stackTrace");
    }
  }

  Future<void> _copyFile(SmbConnect smb) async {
    setState(() {
      _copyFileResult = null;
      _copyFileError = null;
      _isCopyingFile = true;
    });

    try {
      final file = await _createAndFillFileBeforeReading(smb);
      final fileToCopy = await smb.file(smbTestConfig.testFilePath);
      final reader = await smb.openRead(fileToCopy);
      final contents = await reader.asyncMap((bytes) => utf8.decode(bytes)).join("");
      await _deleteAfterReading(smb, file);
      setState(() {
        _copyFileResult = "File path: ${fileToCopy.path}\n"
            "File name: ${fileToCopy.name}\n"
            "File contents length: ${contents.length} chars\n\n"
            "Content preview:\n${contents.length > 220 ? '${contents.substring(0, 220)}...' : contents}";
        _isCopyingFile = false;
      });
    } catch (e, stackTrace) {
      setState(() {
        _copyFileError = "Failed to copy file: $e\n"
            "Stack trace: ${stackTrace.toString().split('\n').take(3).join('\n')}";
        _isCopyingFile = false;
      });
      debugPrint("Failed to copy file: $e\n$stackTrace");
    }
  }

  void _resetStates() {
    connect = null;
    connectionStatus = null;
    _filesResult = null;
    _filesError = null;
    _isListingFiles = false;
    _copyFileResult = null;
    _copyFileError = null;
    _isCopyingFile = false;
  }

  Center _getDialectButton({DialectVersion dialect = DialectVersion.SMB311}) => Center(
        child: SizedBox(
          width: 240,
          child: ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) _connectToServer(dialect);
            },
            child: Text('Connect with ${dialect.name}'),
          ),
        ),
      );

  Column _getButtons() => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          _getDialectButton(dialect: DialectVersion.SMB1),
          const SizedBox(height: 15),
          _getDialectButton(dialect: DialectVersion.SMB202),
          const SizedBox(height: 15),
          _getDialectButton(dialect: DialectVersion.SMB210),
          const SizedBox(height: 15),
          _getDialectButton(dialect: DialectVersion.SMB300),
          const SizedBox(height: 15),
          _getDialectButton(dialect: DialectVersion.SMB302),
          const SizedBox(height: 15),
          _getDialectButton(),
          const SizedBox(height: 15),
          _getClearAllButton(),
          const SizedBox(height: 15),
        ],
      );

  ElevatedButton _getClearAllButton() => ElevatedButton(
      child: const Text("Clear"),
      onPressed: () => setState(() {
            _resetStates();
          }));

  Column _getResults() => Column(
        children: [
          if (_isListingFiles)
            const Column(
              children: [
                Center(child: CircularProgressIndicator()),
                SizedBox(height: 10),
                Text("Listing files..."),
              ],
            )
          else if (_filesResult != null)
            Text(_filesResult!)
          else if (_filesError != null)
            Text(_filesError!, style: TextStyle(color: Colors.red)),
          const SizedBox(height: 20),
          if (_isCopyingFile)
            const Column(
              children: [
                Center(child: CircularProgressIndicator()),
                SizedBox(height: 10),
                Text("Copying file..."),
              ],
            )
          else if (_copyFileResult != null)
            Text(_copyFileResult!)
          else if (_copyFileError != null)
            Text(_copyFileError!, style: TextStyle(color: Colors.red)),
        ],
      );

  SizedBox _getConnectionStatus() =>
      (connectionStatus != null) ? SizedBox(height: 20, child: Text(connectionStatus!)) : SizedBox(height: 20);

  Column _getInputSizeField() => Column(
    children: [
      const SizedBox(height: 16),
      TextFormField(
          controller: bufferSizeController,
          decoration:
              const InputDecoration(labelText: 'Buffer size in KB'),
          keyboardType: TextInputType.number,
          enabled: !_isCopyingFile && !_isListingFiles,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter buffer size';
            }
            final intValue = int.tryParse(value);
            if (intValue == null) {
              return 'Please enter a valid number';
            }
            if (intValue <= 0) {
              return 'Buffer size must be greater than 0';
            }
            return null;
          }),
      ]
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            title: const Text('SMB2-3 example app'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                _resetStates();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _getConnectionStatus(),
                    _getInputSizeField(),
                    _getButtons(),
                    _getResults(),
                  ],
                ),
            )),
          ),
        ),
      );
}
