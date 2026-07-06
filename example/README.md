# smb_connect_example

## Description
The application demonstrates the capabilities of the `smb_connect` plugin for working with an SMB server (Samba). The example shows connecting to a server with various SMB protocol versions and file operations: creation, copying, deletion.


## Detailed Description
1. Fill in the connection parameters on the login screen:
   - SMB server host address
   - Username and password
   - Domain (optional)
   - Paths to the test folder and file
2. Select the SMB protocol version for connection
3. Upon successful connection, the application will automatically:
   - Display a list of files in the specified directory
   - Download the specified file from the the test folder

### Screenshots

#### login screen

![login screen](screenshots/1_login_screen.png)

After launching the application, you need to enter:
- Server address
- Login
- Password
- Path to test directory
- Path to test file
- (Optional) domain

Default values can be found in the [configuration file](lib/test_config.dart).

After that, you need to click the `Login` button to go to the main screen.

#### main screen
![Main screen](screenshots/2_launched.png)

#### successful connection and file operations
![Successful connection and file operations](screenshots/3_full_success.png)

#### connection error
![Connection error](screenshots/4_connection_failed.png)

#### connection lost during operation

![Connection lost during operation](screenshots/5_lost_connection.png)

Scenario:
   1. Server is working correctly
   2. Request for operation execution has been sent
   3. Connection to the server is interrupted
   4. Exception: "can't send request"

#### packet flow graph (encryption disabled)
![Packet flow graph (encryption disabled)](screenshots/6_flow_graph_not_encrypted.png)

#### packet flow graph (encryption enabled)
![Packet flow graph (encryption enabled)](screenshots/7_flow_graph_encrypted.png)

#### packet flow graph (encryption enabled, packets decrypted in wireshark)
![Packet flow graph (encryption enabled, packets decrypted in wireshark)](screenshots/8_flow_graph_decrypted.png)
