// SPDX-FileCopyrightText: 2025-2026 Open Mobile Platform LLC <community@omp.ru>
// SPDX-License-Identifier: Apache-2.0

import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:smb_connect/smb_connect.dart';
import 'package:smb_connect/src/utils/extensions.dart';

final String _dir = '/public/';

void main() async {
  final connect = await SmbConnect.connectAuth(
    host: "127.0.0.1",
    username: "user",
    password: "user",
    domain: "",
    // minDialect: DialectVersion.SMB311,
    // maxDialect: DialectVersion.SMB1,
    // forceSmb1: true,
  );

  // List of Samba Shares
  try {
    var shares = await connect.listShares();
    print(shares.map((e) => e.path).join(","));
  } catch (e) {
    print("Error: $e");
  }

  SmbFile folder;
  try {
    // Get list of files and folders
    folder = await connect.file(_dir);
    List<SmbFile> files = await connect.listFiles(folder);
    print(files.map((e) => e.path).join(","));
  } catch (e) {
    print(e);
  }

  SmbFile folder2 = await connect.createFolder("${_dir}test");
  print("Created test folder");
  assert(folder2.isDirectory());

  SmbFile file2 = await connect.createFile("${_dir}test/test2.txt");
  print("Created test file");
  assert(file2.isExist);

  await connect.delete(folder2);
  print("Deleted test file");

  // Create empty file
  SmbFile file = await connect.createFile("${_dir}test.txt");
  print("File exists: ${file.isExist}");

  // Stream write (for example text data)
  IOSink writer = await connect.openWrite(file);
  writer.add(utf8.encode("Lorem ipsum dolor sit amet, consectetur adipiscing elit"));
  await writer.flush();
  await writer.close();
  print("File was changed");

  // Create empty file
  SmbFile bigFile = await connect.createFile("${_dir}bigFile.dat");
  print("File exists: ${file.isExist}");
  var contents = Uint8List(1024 * 1024 * 10);
  contents.fill();

  try {
    // Stream write (for example text data)
    IOSink bigFileWriter = await connect.openWrite(bigFile);
    bigFileWriter.add(contents);
    await bigFileWriter.flush();
    await bigFileWriter.close();
    print("Big file was written");
  } catch (err) {
    print(err);
  }

  SmbFile bigFileCopy = await connect.file("${_dir}bigFile.dat");
  print("bigFile to copy: ${bigFileCopy.path}");

  // Stream read
  Stream<Uint8List> reader = await connect.openRead(file);
  var s = await reader.asyncMap((event) => utf8.decode(event)).join("");
  print("File contents: $s");

  // Rename file
  file = await connect.rename(file, "${_dir}test2.txt");
  print("File renamed: ${file.path}");

  // Delete file
  await connect.delete(file);
  print("File deleted");

  // Close connection
  await connect.close();
  print("Connection closed");
  exit(0);
}
