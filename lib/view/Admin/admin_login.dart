import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:zptc_connect/res/Constants/app_colors.dart';
import 'package:zptc_connect/view/Admin/admindashboard.dart';
import 'package:zptc_connect/view/Admin/superadmindashboard.dart';
import 'package:zptc_connect/view/role_selection.dart';

class MobilePasswordLoginScreen extends StatefulWidget {
  final String role;
  const MobilePasswordLoginScreen(this.role, {super.key});

  @override
  _MobilePasswordLoginScreenState createState() =>
      _MobilePasswordLoginScreenState();
}

class _MobilePasswordLoginScreenState extends State<MobilePasswordLoginScreen> {
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  bool _loading = false;

  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child(
    "allLoginList",
  );

  bool _isValidMobile(String mobile) {
    final regExp = RegExp(r'^[6-9]\d{9}$');
    return regExp.hasMatch(mobile);
  }

  void login() async {
    final mobile = phoneController.text.trim();
    final password = passwordController.text.trim();

    // ===================== VALIDATIONS =====================
    if (mobile.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Enter mobile number")));
      return;
    }

    if (!_isValidMobile(mobile)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Enter valid 10-digit mobile number starting with 9, 8, 7 or 6",
          ),
        ),
      );
      return;
    }

    if (password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Password cannot be empty")));
      return;
    }
    // =======================================================

    setState(() => _loading = true);

    try {
      final snapshot = await _dbRef.get();

      if (!snapshot.exists) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("No users found")));
        return;
      }

      bool userFound = false;
      Map<dynamic, dynamic> users = snapshot.value as Map<dynamic, dynamic>;

      users.forEach((key, value) {
        if (value['mobile'] == mobile) {
          userFound = true;

          if (value['password'] != password) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("Incorrect password")));
            setState(() => _loading = false);
            return;
          }

          if (value['role'].toString().toLowerCase() !=
              widget.role.toLowerCase()) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("Unauthorized role")));
            setState(() => _loading = false);
            return;
          }

          // ===================== LOGIN SUCCESS =====================
          setState(() => _loading = false);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => widget.role.toLowerCase() == "admin"
                  ? const AdminDashboard()
                  : const SuperAdminGrievances(),
            ),
          );
        }
      });

      if (!userFound) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("User not found")));
      }
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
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
              // =========================
              // AppBar Card
              // =========================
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
                      Expanded(
                        child: Center(
                          child: Text(
                            "${widget.role} Login",
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.home, color: Colors.black87),
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RoleSelectionScreen(),
                            ),
                            (route) => false,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // =========================
              // Login Card
              // =========================
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 8,
                      color: Colors.white.withOpacity(0.95),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Login as ${widget.role}",
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryColorDark,
                              ),
                            ),
                            const SizedBox(height: 20),

                            TextField(
                              controller: phoneController,
                              keyboardType: TextInputType.phone,
                              maxLength: 10,
                              decoration: InputDecoration(
                                labelText: "Mobile Number",
                                prefixText: "+91 ",
                                counterText: "",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            TextField(
                              controller: passwordController,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: "Password",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  backgroundColor: AppColors.primaryColorDark,
                                ),
                                onPressed: _loading ? null : login,
                                child: Text(
                                  _loading ? "Logging in..." : "Login",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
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
            ],
          ),
        ),
      ),
    );
  }
}
