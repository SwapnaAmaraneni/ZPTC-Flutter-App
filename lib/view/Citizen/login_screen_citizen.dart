import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zptc_connect/view/Citizen/CitizenRegistrationScreen%20.dart';
import 'package:zptc_connect/view/Citizen/citizendashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  final _mpinController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child(
    "citizens",
  );

  bool _isLoading = false;
  bool _mpinLogin = false;

  String? _savedMobile;
  String? _savedName;

  @override
  void initState() {
    super.initState();
    _loadSavedUser();
  }

  Future<void> _loadSavedUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? mobile = prefs.getString('mobile');
    if (mobile != null) {
      final snapshot = await _dbRef
          .orderByChild("mobile")
          .equalTo(mobile)
          .once();
      final data = snapshot.snapshot.value;
      if (data != null) {
        final Map<dynamic, dynamic> users = data as Map<dynamic, dynamic>;
        String userKey = users.keys.first;
        var userData = users[userKey];
        if (userData['mpin'] != null) {
          setState(() {
            _savedMobile = mobile;
            _savedName = userData['name'];
            _mpinLogin = true;
          });
        }
      }
    }
  }

  String? _validateMobile(String? value) {
    if (value == null || value.isEmpty) return "Please enter mobile number";
    final pattern = RegExp(r'^[6-9]\d{9}$');
    if (!pattern.hasMatch(value)) return "Enter valid 10-digit mobile number";
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return "Please enter password";
    if (value.length < 6) return "Password must be at least 6 characters";
    return null;
  }

  // Password login (first-time)
  void _loginWithPassword() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    String mobile = _mobileController.text.trim();
    String password = _passwordController.text.trim();

    try {
      final snapshot = await _dbRef
          .orderByChild("mobile")
          .equalTo(mobile)
          .once();
      final data = snapshot.snapshot.value;

      if (data != null) {
        final Map<dynamic, dynamic> users = data as Map<dynamic, dynamic>;
        String userKey = users.keys.first;
        var userData = users[userKey];

        if (userData['password'] == password) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Login Successful")));

          _savedName = userData['name'];

          if (userData['mpin'] == null) {
            // first-time login -> set MPIN
            _showSetMpinDialog(userKey);
          } else {
            // save mobile + name locally
            SharedPreferences prefs = await SharedPreferences.getInstance();
            await prefs.setString('mobile', mobile);
            await prefs.setString('name', _savedName!);
            setState(() {
              _savedMobile = mobile;
              _mpinLogin = true;
            });
          }
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Incorrect password")));
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Mobile number not registered")),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $error")));
    }

    setState(() => _isLoading = false);
  }

  // MPIN login
  void _loginWithMpin() async {
    String mpin = _mpinController.text.trim();
    if (mpin.length != 4) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Enter valid 4-digit MPIN")));
      return;
    }

    setState(() => _isLoading = true);
    String mobile = _savedMobile ?? _mobileController.text.trim();

    try {
      final snapshot = await _dbRef
          .orderByChild("mobile")
          .equalTo(mobile)
          .once();
      final data = snapshot.snapshot.value;

      if (data != null) {
        final Map<dynamic, dynamic> users = data as Map<dynamic, dynamic>;
        String userKey = users.keys.first;
        var userData = users[userKey];

       if (userData['mpin'] == mpin) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("MPIN Login Successful")),
  );

  // Navigate to dashboard
  if (!mounted) return;
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (context) => const CitizenDashboard(),
    ),
  );
} else {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(const SnackBar(content: Text("Incorrect MPIN")));
}
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Mobile number not registered")),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $error")));
    }

    setState(() => _isLoading = false);
  }

  void _showSetMpinDialog(String userKey) {
    final _newMpinController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Title + Close
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Set 4-digit MPIN",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3C72),
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: Colors.grey),
                  ),
                ],
              ),

              const SizedBox(height: 10),
              const Divider(),
              const SizedBox(height: 10),

              /// Instruction
              const Text(
                "Create a secure 4-digit MPIN",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),

              const SizedBox(height: 18),

              /// MPIN Field
              TextField(
                controller: _newMpinController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock, color: Color(0xFF1E3C72)),
                  hintText: "Enter 4-digit MPIN",
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  counterText: "",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 22),

              /// Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3C72),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    String mpin = _newMpinController.text.trim();

                    if (mpin.length != 4) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("MPIN must be 4 digits")),
                      );
                      return;
                    }

                    Navigator.of(context).pop(); // Close dialog FIRST

                    if (!mounted) return;
                    setState(() => _isLoading = true);

                    try {
                      await _dbRef.child(userKey).update({"mpin": mpin});

                      SharedPreferences prefs =
                          await SharedPreferences.getInstance();

                      // ⚠ IMPORTANT: get mobile correctly
                      String mobileToSave =
                          _savedMobile ?? _mobileController.text.trim();

                      await prefs.setString('mobile', mobileToSave);
                      await prefs.setString('name', _savedName ?? '');

                      if (!mounted) return;

                      setState(() {
                        _savedMobile = mobileToSave;
                        _mpinLogin = true;
                        _isLoading = false; // ✅ STOP LOADER HERE
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("MPIN set successfully")),
                      );
                    } catch (error) {
                      if (!mounted) return;
                      setState(() => _isLoading = false); // ✅ stop on error too

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Error setting MPIN: $error")),
                      );
                    }
                  },
                  child: const Text(
                    "Save MPIN",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _forgotMpinDialog() {
    final _forgotMobileController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Title + Close
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Reset MPIN",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3C72),
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: Colors.grey),
                  ),
                ],
              ),

              const SizedBox(height: 10),
              const Divider(),
              const SizedBox(height: 10),

              /// Instruction Text
              const Text(
                "Enter your registered mobile number",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),

              const SizedBox(height: 18),

              /// Mobile Field
              TextField(
                controller: _forgotMobileController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.phone, color: Color(0xFF1E3C72)),
                  hintText: "Mobile Number",
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  counterText: "",
                ),
              ),

              const SizedBox(height: 22),

              /// Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3C72),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    String mobile = _forgotMobileController.text.trim();

                    if (mobile.length != 10) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Enter valid mobile number"),
                        ),
                      );
                      return;
                    }

                    final snapshot = await _dbRef
                        .orderByChild("mobile")
                        .equalTo(mobile)
                        .once();
                    final data = snapshot.snapshot.value;

                    if (data == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Mobile number not registered"),
                        ),
                      );
                      return;
                    }

                    final Map<dynamic, dynamic> users =
                        data as Map<dynamic, dynamic>;
                    String userKey = users.keys.first;

                    Navigator.pop(context);
                    _showSetMpinDialog(userKey);
                  },
                  child: const Text(
                    "Verify & Reset",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E3C72), Color(0xFF2A5298), Color(0xFF4CAF50)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // AppBar like Card
              Card(
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                elevation: 6,
                color: Colors.white.withOpacity(0.95),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.black87,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            "Citizen Login",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.home, color: Colors.black87),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 32,
                    ),
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 8,
                      color: Colors.white.withOpacity(0.95),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_mpinLogin &&
                                  _savedName != null &&
                                  _savedMobile != null)
                                Column(
                                  children: [
                                    Text(
                                      "Name: $_savedName",
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "Mobile: +91 $_savedMobile",
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                ),
                              if (!_mpinLogin)
                                TextFormField(
                                  controller: _mobileController,
                                  keyboardType: TextInputType.phone,
                                  maxLength: 10,
                                  decoration: InputDecoration(
                                    labelText: "Mobile Number",
                                    prefixText: "+91 ",
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  validator: _validateMobile,
                                ),
                              if (!_mpinLogin) const SizedBox(height: 16),
                              if (!_mpinLogin)
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: true,
                                  decoration: InputDecoration(
                                    labelText: "Password",
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  validator: _validatePassword,
                                ),
                              if (_mpinLogin)
                                Column(
                                  children: [
                                    TextFormField(
                                      controller: _mpinController,
                                      maxLength: 4,
                                      keyboardType: TextInputType.number,
                                      obscureText: true,
                                      decoration: InputDecoration(
                                        labelText: "Enter 4-digit MPIN",
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: _forgotMpinDialog,
                                        child: const Text("Forgot MPIN?"),
                                      ),
                                    ),
                                  ],
                                ),
                              const SizedBox(height: 24),
                              _isLoading
                                  ? const CircularProgressIndicator()
                                  : SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          backgroundColor: const Color(
                                            0xFF1E3C72,
                                          ),
                                        ),
                                        onPressed: _mpinLogin
                                            ? _loginWithMpin
                                            : _loginWithPassword,
                                        child: Text(
                                          _mpinLogin
                                              ? "Login with MPIN"
                                              : "Login",
                                          style: const TextStyle(
                                            fontSize: 18,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                              const SizedBox(height: 16),
                              if (!_mpinLogin) // Hide registration for existing users
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const RegistrationScreen(),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    "First-time user? Register here",
                                    style: TextStyle(
                                      color: Color(0xFF2A5298),
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
