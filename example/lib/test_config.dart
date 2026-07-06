// SPDX-FileCopyrightText: 2025-2026 Open Mobile Platform LLC <community@omp.ru>
// SPDX-License-Identifier: Apache-2.0

class SmbTestConfig {
  String domain;
  String password;
  String hostAddr;
  String hostUsername;
  String testFilePath;
  String testFolderPath;
  final String testFileContent;

  SmbTestConfig({
    this.domain = "",
    this.hostAddr = "10.0.2.2",
    this.password = "user",
    this.hostUsername = "user",
    this.testFilePath = "/public/test.txt",
    this.testFolderPath = "/public/",
    this.testFileContent =
        "What determines the fate of humanity in this world: an invisible being, the law, or the hand of the Lord hovering over the world?\nHowever, one thing is for sure, a person has no power even over his will.\nThe Castle i was trying to reach is right in front of me... I am peerless, and there is none to divert me anymore.",
  });
}

final smbTestConfig = SmbTestConfig();
