// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:video_player/video_player.dart';
// import 'package:easy_localization/easy_localization.dart';
// import '../services/auth_service.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   late VideoPlayerController _videoController;
//   late Future<void> _initializeVideo;

//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _confirmPasswordController = TextEditingController();
//   final _nameController = TextEditingController();
//   bool _isLogin = true;
//   bool _obscurePassword = true;
//   bool _obscureConfirmPassword = true;

//   @override
//   void initState() {
//     super.initState();
//     _videoController = VideoPlayerController.asset(
//       'assets/videos/login_bg.mp4',
//     );
//     _initializeVideo = _videoController.initialize().then((_) {
//       _videoController.setLooping(true);
//       _videoController.setVolume(0.0);
//       _videoController.play();
//       setState(() {});
//     });
//   }

//   @override
//   void dispose() {
//     _videoController.dispose();
//     _emailController.dispose();
//     _passwordController.dispose();
//     _confirmPasswordController.dispose();
//     _nameController.dispose();
//     super.dispose();
//   }

//   // Toggle language between English and Urdu
//   void _toggleLanguage() {
//     final currentLocale = context.locale;
//     if (currentLocale.languageCode == 'en') {
//       context.setLocale(const Locale('ur'));
//     } else {
//       context.setLocale(const Locale('en'));
//     }
//   }

//   // Email validation regex (keeping in English)
//   String? _validateEmail(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please enter your email';
//     }
//     final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
//     if (!emailRegex.hasMatch(value)) {
//       return 'Please enter a valid email address';
//     }
//     return null;
//   }

//   // Strong Password validation (keeping in English)
//   String? _validatePassword(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please enter your password';
//     }
//     if (value.length < 8) {
//       return 'Password must be at least 8 characters';
//     }

//     if (!value.contains(RegExp(r'[A-Z]'))) {
//       return 'Password must contain at least one uppercase letter';
//     }

//     if (!value.contains(RegExp(r'[0-9]'))) {
//       return 'Password must contain at least one number';
//     }

//     if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
//       return 'Password must contain at least one special character';
//     }

//     return null;
//   }

//   // Confirm password validation (keeping in English)
//   String? _validateConfirmPassword(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please confirm your password';
//     }
//     if (value != _passwordController.text) {
//       return 'Passwords do not match';
//     }
//     return null;
//   }

//   // Name validation (keeping in English)
//   String? _validateName(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please enter your name';
//     }
//     if (value.length < 2) {
//       return 'Name must be at least 2 characters';
//     }
//     return null;
//   }

//   Future<void> _submit() async {
//     if (_formKey.currentState!.validate()) {
//       final authService = Provider.of<AuthService>(context, listen: false);
//       String? error;

//       if (_isLogin) {
//         error = await authService.signInWithEmail(
//           _emailController.text.trim(),
//           _passwordController.text,
//         );
//       } else {
//         error = await authService.signUpWithEmail(
//           _emailController.text.trim(),
//           _passwordController.text,
//           _nameController.text.trim(),
//         );
//       }

//       if (error == null) {
//         if (mounted) {
//           Navigator.pushReplacementNamed(context, '/home');
//         }
//       } else {
//         if (mounted) {
//           ScaffoldMessenger.of(
//             context,
//           ).showSnackBar(SnackBar(content: Text(error)));
//         }
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final authService = Provider.of<AuthService>(context);

//     // Get screen dimensions once
//     final screenHeight = MediaQuery.of(context).size.height;
//     final screenWidth = MediaQuery.of(context).size.width;

//     return Scaffold(
//       resizeToAvoidBottomInset:
//           false, // Prevents ANY resizing when keyboard opens
//       body: Stack(
//         children: [
//           // FIXED VIDEO BACKGROUND - NEVER MOVES
//           Container(
//             width: screenWidth,
//             height: screenHeight,
//             child: FutureBuilder(
//               future: _initializeVideo,
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return Container(
//                     width: screenWidth,
//                     height: screenHeight,
//                     color: Colors.green,
//                     child: const Center(
//                       child: CircularProgressIndicator(color: Colors.white),
//                     ),
//                   );
//                 }
//                 return SizedBox(
//                   width: screenWidth,
//                   height: screenHeight,
//                   child: VideoPlayer(_videoController),
//                 );
//               },
//             ),
//           ),

//           // Dark Overlay - STAYS FIXED
//           Container(
//             width: screenWidth,
//             height: screenHeight,
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//                 colors: [
//                   Colors.black.withOpacity(0.4),
//                   Colors.black.withOpacity(0.7),
//                 ],
//               ),
//             ),
//           ),

//           // SCROLLABLE CONTENT - ONLY THIS MOVES
//           SafeArea(
//             child: SingleChildScrollView(
//               physics: const BouncingScrollPhysics(),
//               child: Column(
//                 children: [
//                   // Language Toggle Button - Top Right
//                   Padding(
//                     padding: const EdgeInsets.all(8.0),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: [
//                         Container(
//                           decoration: BoxDecoration(
//                             color: Colors.white.withOpacity(0.2),
//                             borderRadius: BorderRadius.circular(30),
//                             border: Border.all(
//                               color: Colors.white.withOpacity(0.3),
//                               width: 1,
//                             ),
//                           ),
//                           child: IconButton(
//                             icon: Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 Icon(
//                                   context.locale.languageCode == 'en'
//                                       ? Icons.g_translate
//                                       : Icons.language,
//                                   color: Colors.white,
//                                   size: 20,
//                                 ),
//                                 const SizedBox(width: 4),
//                                 Text(
//                                   context.locale.languageCode == 'en'
//                                       ? '🇬🇧 EN'
//                                       : '🇵🇰 اردو',
//                                   style: const TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 12,
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             onPressed: _toggleLanguage,
//                             tooltip: 'Change Language',
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),

//                   SizedBox(height: screenHeight * 0.02),

//                   // Transparent Glass Card - CENTERED
//                   Container(
//                     margin: EdgeInsets.symmetric(
//                       horizontal: screenWidth * 0.05,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(30),
//                       border: Border.all(
//                         color: Colors.white.withOpacity(0.3),
//                         width: 1,
//                       ),
//                     ),
//                     child: Padding(
//                       padding: const EdgeInsets.all(28.0),
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           // Logo
//                           Container(
//                             padding: const EdgeInsets.all(16),
//                             decoration: BoxDecoration(
//                               color: Colors.white.withOpacity(0.2),
//                               shape: BoxShape.circle,
//                             ),
//                             child: const Icon(
//                               Icons.agriculture,
//                               size: 55,
//                               color: Colors.white,
//                             ),
//                           ),
//                           const SizedBox(height: 20),

//                           // Title
//                           const Text(
//                             'AgroSmart',
//                             style: TextStyle(
//                               fontSize: 34,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.white,
//                               letterSpacing: 1.5,
//                               shadows: [
//                                 Shadow(
//                                   blurRadius: 10,
//                                   color: Colors.black45,
//                                   offset: Offset(2, 2),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           const SizedBox(height: 8),

//                           // Subtitle
//                           Text(
//                             _isLogin
//                                 ? 'login.welcome_back'.tr()
//                                 : 'login.create_account'.tr(),
//                             style: TextStyle(
//                               fontSize: 16,
//                               color: Colors.white.withOpacity(0.9),
//                               shadows: [
//                                 const Shadow(
//                                   blurRadius: 5,
//                                   color: Colors.black45,
//                                 ),
//                               ],
//                             ),
//                           ),
//                           const SizedBox(height: 35),

//                           // Form Fields
//                           Form(
//                             key: _formKey,
//                             child: Column(
//                               children: [
//                                 // Full Name field (only in Sign Up mode)
//                                 if (!_isLogin) ...[
//                                   _buildTransparentTextField(
//                                     controller: _nameController,
//                                     label: 'login.full_name'.tr(),
//                                     hint: 'login.name_hint'.tr(),
//                                     icon: Icons.person,
//                                     validator: _validateName,
//                                   ),
//                                   const SizedBox(height: 15),
//                                 ],

//                                 // Email field
//                                 _buildTransparentTextField(
//                                   controller: _emailController,
//                                   label: 'login.email'.tr(),
//                                   hint: 'login.email_hint'.tr(),
//                                   icon: Icons.email,
//                                   validator: _validateEmail,
//                                 ),
//                                 const SizedBox(height: 15),

//                                 // Password field
//                                 _buildTransparentTextField(
//                                   controller: _passwordController,
//                                   label: 'login.password'.tr(),
//                                   hint: 'login.password_hint'.tr(),
//                                   icon: Icons.lock,
//                                   obscureText: _obscurePassword,
//                                   onToggleVisibility: () {
//                                     setState(() {
//                                       _obscurePassword = !_obscurePassword;
//                                     });
//                                   },
//                                   validator: _validatePassword,
//                                 ),

//                                 // Confirm Password field (only in Sign Up mode)
//                                 if (!_isLogin) ...[
//                                   const SizedBox(height: 15),
//                                   _buildTransparentTextField(
//                                     controller: _confirmPasswordController,
//                                     label: 'login.confirm_password'.tr(),
//                                     hint: 'login.confirm_password_hint'.tr(),
//                                     icon: Icons.lock_outline,
//                                     obscureText: _obscureConfirmPassword,
//                                     onToggleVisibility: () {
//                                       setState(() {
//                                         _obscureConfirmPassword =
//                                             !_obscureConfirmPassword;
//                                       });
//                                     },
//                                     validator: _validateConfirmPassword,
//                                   ),
//                                 ],
//                               ],
//                             ),
//                           ),

//                           const SizedBox(height: 35),

//                           // Submit Button
//                           authService.isLoading
//                               ? const CircularProgressIndicator(
//                                   color: Colors.white,
//                                 )
//                               : SizedBox(
//                                   width: double.infinity,
//                                   child: ElevatedButton(
//                                     onPressed: _submit,
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor: Colors.green,
//                                       foregroundColor: Colors.white,
//                                       padding: const EdgeInsets.symmetric(
//                                         vertical: 14,
//                                       ),
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius: BorderRadius.circular(15),
//                                       ),
//                                       elevation: 5,
//                                     ),
//                                     child: Text(
//                                       _isLogin
//                                           ? 'login.login_btn'.tr()
//                                           : 'login.signup_btn'.tr(),
//                                       style: const TextStyle(
//                                         fontSize: 18,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                 ),

//                           const SizedBox(height: 15),

//                           // Toggle between Login and Sign Up
//                           TextButton(
//                             onPressed: () {
//                               setState(() {
//                                 _isLogin = !_isLogin;
//                                 _confirmPasswordController.clear();
//                               });
//                             },
//                             child: Text(
//                               _isLogin
//                                   ? 'login.dont_have_account'.tr()
//                                   : 'login.already_have_account'.tr(),
//                               style: TextStyle(
//                                 color: Colors.white.withOpacity(0.9),
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),

//                   SizedBox(height: screenHeight * 0.05),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTransparentTextField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required IconData icon,
//     required String? Function(String?) validator,
//     bool obscureText = false,
//     VoidCallback? onToggleVisibility,
//   }) {
//     return TextFormField(
//       controller: controller,
//       obscureText: obscureText,
//       style: const TextStyle(color: Colors.white, fontSize: 16),
//       decoration: InputDecoration(
//         labelText: label,
//         labelStyle: TextStyle(color: Colors.white.withOpacity(0.9)),
//         hintText: hint,
//         hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
//         prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.9)),
//         suffixIcon: onToggleVisibility != null
//             ? IconButton(
//                 icon: Icon(
//                   obscureText ? Icons.visibility_off : Icons.visibility,
//                   color: Colors.white.withOpacity(0.9),
//                 ),
//                 onPressed: onToggleVisibility,
//               )
//             : null,
//         filled: true,
//         fillColor: Colors.white.withOpacity(0.15),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(15),
//           borderSide: BorderSide(
//             color: Colors.white.withOpacity(0.3),
//             width: 1,
//           ),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(15),
//           borderSide: const BorderSide(color: Colors.white, width: 2),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(15),
//           borderSide: BorderSide(
//             color: Colors.red.withOpacity(0.7),
//             width: 1.5,
//           ),
//         ),
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(15),
//           borderSide: BorderSide(color: Colors.red.withOpacity(0.9), width: 2),
//         ),
//         errorStyle: const TextStyle(color: Colors.redAccent),
//       ),
//       validator: validator,
//     );
//   }
// }

//after fix
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:video_player/video_player.dart';
// import 'package:easy_localization/easy_localization.dart';
// import '../services/auth_service.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   late VideoPlayerController _videoController;
//   late Future<void> _initializeVideo;

//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _confirmPasswordController = TextEditingController();
//   final _nameController = TextEditingController();
//   bool _isLogin = true;
//   bool _obscurePassword = true;
//   bool _obscureConfirmPassword = true;

//   @override
//   void initState() {
//     super.initState();
//     _videoController = VideoPlayerController.asset(
//       'assets/videos/login_bg.mp4',
//     );
//     _initializeVideo = _videoController.initialize().then((_) {
//       _videoController.setLooping(true);
//       _videoController.setVolume(0.0);
//       _videoController.play();
//       setState(() {});
//     });
//   }

//   @override
//   void dispose() {
//     _videoController.dispose();
//     _emailController.dispose();
//     _passwordController.dispose();
//     _confirmPasswordController.dispose();
//     _nameController.dispose();
//     super.dispose();
//   }

//   void _toggleLanguage() {
//     final currentLocale = context.locale;
//     if (currentLocale.languageCode == 'en') {
//       context.setLocale(const Locale('ur'));
//     } else {
//       context.setLocale(const Locale('en'));
//     }
//   }

//   String? _validateEmail(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please enter your email';
//     }
//     final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
//     if (!emailRegex.hasMatch(value)) {
//       return 'Please enter a valid email address';
//     }
//     return null;
//   }

//   String? _validatePassword(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please enter your password';
//     }
//     if (value.length < 8) {
//       return 'Password must be at least 8 characters';
//     }
//     if (!value.contains(RegExp(r'[A-Z]'))) {
//       return 'Password must contain at least one uppercase letter';
//     }
//     if (!value.contains(RegExp(r'[0-9]'))) {
//       return 'Password must contain at least one number';
//     }
//     if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
//       return 'Password must contain at least one special character';
//     }
//     return null;
//   }

//   String? _validateConfirmPassword(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please confirm your password';
//     }
//     if (value != _passwordController.text) {
//       return 'Passwords do not match';
//     }
//     return null;
//   }

//   String? _validateName(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please enter your name';
//     }
//     if (value.length < 2) {
//       return 'Name must be at least 2 characters';
//     }
//     return null;
//   }

//   Future<void> _submit() async {
//     if (_formKey.currentState!.validate()) {
//       final authService = Provider.of<AuthService>(context, listen: false);
//       String? error;

//       if (_isLogin) {
//         error = await authService.signInWithEmail(
//           _emailController.text.trim(),
//           _passwordController.text,
//         );
//       } else {
//         error = await authService.signUpWithEmail(
//           _emailController.text.trim(),
//           _passwordController.text,
//           _nameController.text.trim(),
//         );
//       }

//       if (error == null) {
//         if (mounted) {
//           Navigator.pushReplacementNamed(context, '/home');
//         }
//       } else {
//         if (mounted) {
//           ScaffoldMessenger.of(
//             context,
//           ).showSnackBar(SnackBar(content: Text(error)));
//         }
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final authService = Provider.of<AuthService>(context);
//     final screenWidth = MediaQuery.of(context).size.width;

//     return Scaffold(
//       resizeToAvoidBottomInset: false, // Prevents video from resizing
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         child: Stack(
//           children: [
//             // FIXED VIDEO BACKGROUND - Using Container with fixed size
//             Container(
//               width: double.infinity,
//               height: double.infinity,
//               child: FutureBuilder(
//                 future: _initializeVideo,
//                 builder: (context, snapshot) {
//                   if (snapshot.connectionState == ConnectionState.waiting) {
//                     return Container(
//                       width: double.infinity,
//                       height: double.infinity,
//                       color: Colors.green,
//                       child: const Center(
//                         child: CircularProgressIndicator(color: Colors.white),
//                       ),
//                     );
//                   }
//                   return VideoPlayer(_videoController);
//                 },
//               ),
//             ),

//             // Dark Overlay - FIXED
//             Container(
//               width: double.infinity,
//               height: double.infinity,
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [
//                     Colors.black.withOpacity(0.4),
//                     Colors.black.withOpacity(0.7),
//                   ],
//                 ),
//               ),
//             ),

//             // SCROLLABLE CONTENT - Only this part moves
//             SafeArea(
//               child: SingleChildScrollView(
//                 physics: const BouncingScrollPhysics(),
//                 keyboardDismissBehavior:
//                     ScrollViewKeyboardDismissBehavior.onDrag,
//                 child: Padding(
//                   padding: EdgeInsets.only(
//                     bottom: MediaQuery.of(context)
//                         .viewInsets
//                         .bottom, // This pushes content up when keyboard opens
//                   ),
//                   child: Column(
//                     children: [
//                       // Language Toggle Button
//                       Padding(
//                         padding: const EdgeInsets.all(8.0),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.end,
//                           children: [
//                             Container(
//                               decoration: BoxDecoration(
//                                 color: Colors.white.withOpacity(0.2),
//                                 borderRadius: BorderRadius.circular(30),
//                                 border: Border.all(
//                                   color: Colors.white.withOpacity(0.3),
//                                   width: 1,
//                                 ),
//                               ),
//                               child: IconButton(
//                                 icon: Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     Icon(
//                                       context.locale.languageCode == 'en'
//                                           ? Icons.g_translate
//                                           : Icons.language,
//                                       color: Colors.white,
//                                       size: 20,
//                                     ),
//                                     const SizedBox(width: 4),
//                                     Text(
//                                       context.locale.languageCode == 'en'
//                                           ? '🇬🇧 EN'
//                                           : '🇵🇰 اردو',
//                                       style: const TextStyle(
//                                         color: Colors.white,
//                                         fontSize: 12,
//                                         fontWeight: FontWeight.w500,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 onPressed: _toggleLanguage,
//                                 tooltip: 'Change Language',
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),

//                       SizedBox(
//                         height: MediaQuery.of(context).size.height * 0.02,
//                       ),

//                       // Transparent Glass Card
//                       Container(
//                         margin: EdgeInsets.symmetric(
//                           horizontal: screenWidth * 0.05,
//                         ),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(30),
//                           border: Border.all(
//                             color: Colors.white.withOpacity(0.3),
//                             width: 1,
//                           ),
//                         ),
//                         child: Padding(
//                           padding: const EdgeInsets.all(28.0),
//                           child: Column(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               // Logo
//                               Container(
//                                 padding: const EdgeInsets.all(16),
//                                 decoration: BoxDecoration(
//                                   color: Colors.white.withOpacity(0.2),
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: const Icon(
//                                   Icons.agriculture,
//                                   size: 55,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                               const SizedBox(height: 20),

//                               // Title
//                               const Text(
//                                 'AgroSmart',
//                                 style: TextStyle(
//                                   fontSize: 34,
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.white,
//                                   letterSpacing: 1.5,
//                                   shadows: [
//                                     Shadow(
//                                       blurRadius: 10,
//                                       color: Colors.black45,
//                                       offset: Offset(2, 2),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               const SizedBox(height: 8),

//                               // Subtitle
//                               Text(
//                                 _isLogin
//                                     ? 'login.welcome_back'.tr()
//                                     : 'login.create_account'.tr(),
//                                 style: TextStyle(
//                                   fontSize: 16,
//                                   color: Colors.white.withOpacity(0.9),
//                                 ),
//                               ),
//                               const SizedBox(height: 35),

//                               // Form Fields
//                               Form(
//                                 key: _formKey,
//                                 child: Column(
//                                   children: [
//                                     if (!_isLogin) ...[
//                                       _buildTransparentTextField(
//                                         controller: _nameController,
//                                         label: 'login.full_name'.tr(),
//                                         hint: 'login.name_hint'.tr(),
//                                         icon: Icons.person,
//                                         validator: _validateName,
//                                       ),
//                                       const SizedBox(height: 15),
//                                     ],
//                                     _buildTransparentTextField(
//                                       controller: _emailController,
//                                       label: 'login.email'.tr(),
//                                       hint: 'login.email_hint'.tr(),
//                                       icon: Icons.email,
//                                       validator: _validateEmail,
//                                     ),
//                                     const SizedBox(height: 15),
//                                     _buildTransparentTextField(
//                                       controller: _passwordController,
//                                       label: 'login.password'.tr(),
//                                       hint: 'login.password_hint'.tr(),
//                                       icon: Icons.lock,
//                                       obscureText: _obscurePassword,
//                                       onToggleVisibility: () {
//                                         setState(() {
//                                           _obscurePassword = !_obscurePassword;
//                                         });
//                                       },
//                                       validator: _validatePassword,
//                                     ),
//                                     if (!_isLogin) ...[
//                                       const SizedBox(height: 15),
//                                       _buildTransparentTextField(
//                                         controller: _confirmPasswordController,
//                                         label: 'login.confirm_password'.tr(),
//                                         hint: 'login.confirm_password_hint'
//                                             .tr(),
//                                         icon: Icons.lock_outline,
//                                         obscureText: _obscureConfirmPassword,
//                                         onToggleVisibility: () {
//                                           setState(() {
//                                             _obscureConfirmPassword =
//                                                 !_obscureConfirmPassword;
//                                           });
//                                         },
//                                         validator: _validateConfirmPassword,
//                                       ),
//                                     ],
//                                   ],
//                                 ),
//                               ),

//                               const SizedBox(height: 35),

//                               // Submit Button
//                               authService.isLoading
//                                   ? const CircularProgressIndicator(
//                                       color: Colors.white,
//                                     )
//                                   : SizedBox(
//                                       width: double.infinity,
//                                       child: ElevatedButton(
//                                         onPressed: _submit,
//                                         style: ElevatedButton.styleFrom(
//                                           backgroundColor: Colors.green,
//                                           foregroundColor: Colors.white,
//                                           padding: const EdgeInsets.symmetric(
//                                             vertical: 14,
//                                           ),
//                                           shape: RoundedRectangleBorder(
//                                             borderRadius: BorderRadius.circular(
//                                               15,
//                                             ),
//                                           ),
//                                           elevation: 5,
//                                         ),
//                                         child: Text(
//                                           _isLogin
//                                               ? 'login.login_btn'.tr()
//                                               : 'login.signup_btn'.tr(),
//                                           style: const TextStyle(
//                                             fontSize: 18,
//                                             fontWeight: FontWeight.bold,
//                                           ),
//                                         ),
//                                       ),
//                                     ),

//                               const SizedBox(height: 15),

//                               TextButton(
//                                 onPressed: () {
//                                   setState(() {
//                                     _isLogin = !_isLogin;
//                                     _confirmPasswordController.clear();
//                                   });
//                                 },
//                                 child: Text(
//                                   _isLogin
//                                       ? 'login.dont_have_account'.tr()
//                                       : 'login.already_have_account'.tr(),
//                                   style: TextStyle(
//                                     color: Colors.white.withOpacity(0.9),
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),

//                       SizedBox(height: 50), // Extra bottom padding
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildTransparentTextField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required IconData icon,
//     required String? Function(String?) validator,
//     bool obscureText = false,
//     VoidCallback? onToggleVisibility,
//   }) {
//     return TextFormField(
//       controller: controller,
//       obscureText: obscureText,
//       style: const TextStyle(color: Colors.white, fontSize: 16),
//       decoration: InputDecoration(
//         labelText: label,
//         labelStyle: TextStyle(color: Colors.white.withOpacity(0.9)),
//         hintText: hint,
//         hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
//         prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.9)),
//         suffixIcon: onToggleVisibility != null
//             ? IconButton(
//                 icon: Icon(
//                   obscureText ? Icons.visibility_off : Icons.visibility,
//                   color: Colors.white.withOpacity(0.9),
//                 ),
//                 onPressed: onToggleVisibility,
//               )
//             : null,
//         filled: true,
//         fillColor: Colors.white.withOpacity(0.15),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(15),
//           borderSide: BorderSide(
//             color: Colors.white.withOpacity(0.3),
//             width: 1,
//           ),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(15),
//           borderSide: const BorderSide(color: Colors.white, width: 2),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(15),
//           borderSide: BorderSide(
//             color: Colors.red.withOpacity(0.7),
//             width: 1.5,
//           ),
//         ),
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(15),
//           borderSide: BorderSide(color: Colors.red.withOpacity(0.9), width: 2),
//         ),
//         errorStyle: const TextStyle(color: Colors.redAccent),
//       ),
//       validator: validator,
//     );
//   }
// }

//after fix 2
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:video_player/video_player.dart';
// import 'package:easy_localization/easy_localization.dart';
// import '../services/auth_service.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   late VideoPlayerController _videoController;
//   late Future<void> _initializeVideo;

//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _confirmPasswordController = TextEditingController();
//   final _nameController = TextEditingController();
//   bool _isLogin = true;
//   bool _obscurePassword = true;
//   bool _obscureConfirmPassword = true;

//   @override
//   void initState() {
//     super.initState();
//     _videoController = VideoPlayerController.asset(
//       'assets/videos/login_bg.mp4',
//     );
//     _initializeVideo = _videoController.initialize().then((_) {
//       _videoController.setLooping(true);
//       _videoController.setVolume(0.0);
//       _videoController.play();
//       setState(() {});
//     });
//   }

//   @override
//   void dispose() {
//     _videoController.dispose();
//     _emailController.dispose();
//     _passwordController.dispose();
//     _confirmPasswordController.dispose();
//     _nameController.dispose();
//     super.dispose();
//   }

//   void _toggleLanguage() {
//     final currentLocale = context.locale;
//     if (currentLocale.languageCode == 'en') {
//       context.setLocale(const Locale('ur'));
//     } else {
//       context.setLocale(const Locale('en'));
//     }
//   }

//   String? _validateEmail(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please enter your email';
//     }
//     final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
//     if (!emailRegex.hasMatch(value)) {
//       return 'Please enter a valid email address';
//     }
//     return null;
//   }

//   String? _validatePassword(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please enter your password';
//     }
//     if (value.length < 8) {
//       return 'Password must be at least 8 characters';
//     }
//     if (!value.contains(RegExp(r'[A-Z]'))) {
//       return 'Password must contain at least one uppercase letter';
//     }
//     if (!value.contains(RegExp(r'[0-9]'))) {
//       return 'Password must contain at least one number';
//     }
//     if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
//       return 'Password must contain at least one special character';
//     }
//     return null;
//   }

//   String? _validateConfirmPassword(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please confirm your password';
//     }
//     if (value != _passwordController.text) {
//       return 'Passwords do not match';
//     }
//     return null;
//   }

//   String? _validateName(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please enter your name';
//     }
//     if (value.length < 2) {
//       return 'Name must be at least 2 characters';
//     }
//     return null;
//   }

//   Future<void> _submit() async {
//     if (_formKey.currentState!.validate()) {
//       final authService = Provider.of<AuthService>(context, listen: false);
//       String? error;

//       if (_isLogin) {
//         error = await authService.signInWithEmail(
//           _emailController.text.trim(),
//           _passwordController.text,
//         );
//       } else {
//         error = await authService.signUpWithEmail(
//           _emailController.text.trim(),
//           _passwordController.text,
//           _nameController.text.trim(),
//         );
//       }

//       if (error == null) {
//         if (mounted) {
//           Navigator.pushReplacementNamed(context, '/home');
//         }
//       } else {
//         if (mounted) {
//           ScaffoldMessenger.of(
//             context,
//           ).showSnackBar(SnackBar(content: Text(error)));
//         }
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final authService = Provider.of<AuthService>(context);
//     final screenWidth = MediaQuery.of(context).size.width;
//     final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

//     return Scaffold(
//       resizeToAvoidBottomInset: false, // Video stays fixed
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         child: Stack(
//           children: [
//             // FIXED VIDEO BACKGROUND
//             Container(
//               width: double.infinity,
//               height: double.infinity,
//               child: FutureBuilder(
//                 future: _initializeVideo,
//                 builder: (context, snapshot) {
//                   if (snapshot.connectionState == ConnectionState.waiting) {
//                     return Container(
//                       color: Colors.green,
//                       child: const Center(
//                         child: CircularProgressIndicator(color: Colors.white),
//                       ),
//                     );
//                   }
//                   return VideoPlayer(_videoController);
//                 },
//               ),
//             ),

//             // Dark Overlay - FIXED
//             Container(
//               width: double.infinity,
//               height: double.infinity,
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [
//                     Colors.black.withOpacity(0.4),
//                     Colors.black.withOpacity(0.7),
//                   ],
//                 ),
//               ),
//             ),

//             // SCROLLABLE CONTENT - Handles keyboard properly
//             SafeArea(
//               child: SingleChildScrollView(
//                 physics: const BouncingScrollPhysics(),
//                 // This bottom padding pushes content up when keyboard opens
//                 padding: EdgeInsets.only(
//                   bottom: keyboardHeight > 0 ? keyboardHeight : 20,
//                 ),
//                 child: Column(
//                   children: [
//                     // Language Toggle Button
//                     Padding(
//                       padding: const EdgeInsets.all(8.0),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.end,
//                         children: [
//                           Container(
//                             decoration: BoxDecoration(
//                               color: Colors.white.withOpacity(0.2),
//                               borderRadius: BorderRadius.circular(30),
//                               border: Border.all(
//                                 color: Colors.white.withOpacity(0.3),
//                                 width: 1,
//                               ),
//                             ),
//                             child: IconButton(
//                               icon: Row(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   Icon(
//                                     context.locale.languageCode == 'en'
//                                         ? Icons.g_translate
//                                         : Icons.language,
//                                     color: Colors.white,
//                                     size: 20,
//                                   ),
//                                   const SizedBox(width: 4),
//                                   Text(
//                                     context.locale.languageCode == 'en'
//                                         ? '🇬🇧 EN'
//                                         : '🇵🇰 اردو',
//                                     style: const TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 12,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               onPressed: _toggleLanguage,
//                               tooltip: 'Change Language',
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),

//                     const SizedBox(height: 20),

//                     // Transparent Glass Card
//                     Container(
//                       margin: EdgeInsets.symmetric(
//                         horizontal: screenWidth * 0.05,
//                       ),
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(30),
//                         border: Border.all(
//                           color: Colors.white.withOpacity(0.3),
//                           width: 1,
//                         ),
//                       ),
//                       child: Padding(
//                         padding: const EdgeInsets.all(28.0),
//                         child: Column(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             // Logo
//                             Container(
//                               padding: const EdgeInsets.all(16),
//                               decoration: BoxDecoration(
//                                 color: Colors.white.withOpacity(0.2),
//                                 shape: BoxShape.circle,
//                               ),
//                               child: const Icon(
//                                 Icons.agriculture,
//                                 size: 55,
//                                 color: Colors.white,
//                               ),
//                             ),
//                             const SizedBox(height: 20),

//                             // Title
//                             const Text(
//                               'AgroSmart',
//                               style: TextStyle(
//                                 fontSize: 34,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.white,
//                                 letterSpacing: 1.5,
//                               ),
//                             ),
//                             const SizedBox(height: 8),

//                             // Subtitle
//                             Text(
//                               _isLogin
//                                   ? 'login.welcome_back'.tr()
//                                   : 'login.create_account'.tr(),
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 color: Colors.white.withOpacity(0.9),
//                               ),
//                             ),
//                             const SizedBox(height: 35),

//                             // Form Fields
//                             Form(
//                               key: _formKey,
//                               child: Column(
//                                 children: [
//                                   if (!_isLogin) ...[
//                                     _buildTransparentTextField(
//                                       controller: _nameController,
//                                       label: 'login.full_name'.tr(),
//                                       hint: 'login.name_hint'.tr(),
//                                       icon: Icons.person,
//                                       validator: _validateName,
//                                     ),
//                                     const SizedBox(height: 15),
//                                   ],
//                                   _buildTransparentTextField(
//                                     controller: _emailController,
//                                     label: 'login.email'.tr(),
//                                     hint: 'login.email_hint'.tr(),
//                                     icon: Icons.email,
//                                     validator: _validateEmail,
//                                   ),
//                                   const SizedBox(height: 15),
//                                   _buildTransparentTextField(
//                                     controller: _passwordController,
//                                     label: 'login.password'.tr(),
//                                     hint: 'login.password_hint'.tr(),
//                                     icon: Icons.lock,
//                                     obscureText: _obscurePassword,
//                                     onToggleVisibility: () {
//                                       setState(() {
//                                         _obscurePassword = !_obscurePassword;
//                                       });
//                                     },
//                                     validator: _validatePassword,
//                                   ),
//                                   if (!_isLogin) ...[
//                                     const SizedBox(height: 15),
//                                     _buildTransparentTextField(
//                                       controller: _confirmPasswordController,
//                                       label: 'login.confirm_password'.tr(),
//                                       hint: 'login.confirm_password_hint'.tr(),
//                                       icon: Icons.lock_outline,
//                                       obscureText: _obscureConfirmPassword,
//                                       onToggleVisibility: () {
//                                         setState(() {
//                                           _obscureConfirmPassword =
//                                               !_obscureConfirmPassword;
//                                         });
//                                       },
//                                       validator: _validateConfirmPassword,
//                                     ),
//                                   ],
//                                 ],
//                               ),
//                             ),

//                             const SizedBox(height: 35),

//                             // Submit Button
//                             authService.isLoading
//                                 ? const CircularProgressIndicator(
//                                     color: Colors.white,
//                                   )
//                                 : SizedBox(
//                                     width: double.infinity,
//                                     child: ElevatedButton(
//                                       onPressed: _submit,
//                                       style: ElevatedButton.styleFrom(
//                                         backgroundColor: Colors.green,
//                                         foregroundColor: Colors.white,
//                                         padding: const EdgeInsets.symmetric(
//                                           vertical: 14,
//                                         ),
//                                         shape: RoundedRectangleBorder(
//                                           borderRadius: BorderRadius.circular(
//                                             15,
//                                           ),
//                                         ),
//                                         elevation: 5,
//                                       ),
//                                       child: Text(
//                                         _isLogin
//                                             ? 'login.login_btn'.tr()
//                                             : 'login.signup_btn'.tr(),
//                                         style: const TextStyle(
//                                           fontSize: 18,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ),
//                                   ),

//                             const SizedBox(height: 15),

//                             TextButton(
//                               onPressed: () {
//                                 setState(() {
//                                   _isLogin = !_isLogin;
//                                   _confirmPasswordController.clear();
//                                 });
//                               },
//                               child: Text(
//                                 _isLogin
//                                     ? 'login.dont_have_account'.tr()
//                                     : 'login.already_have_account'.tr(),
//                                 style: TextStyle(
//                                   color: Colors.white.withOpacity(0.9),
//                                   fontWeight: FontWeight.w500,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),

//                     // Extra bottom space for better scrolling
//                     const SizedBox(height: 30),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildTransparentTextField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required IconData icon,
//     required String? Function(String?) validator,
//     bool obscureText = false,
//     VoidCallback? onToggleVisibility,
//   }) {
//     return TextFormField(
//       controller: controller,
//       obscureText: obscureText,
//       style: const TextStyle(color: Colors.white, fontSize: 16),
//       decoration: InputDecoration(
//         labelText: label,
//         labelStyle: TextStyle(color: Colors.white.withOpacity(0.9)),
//         hintText: hint,
//         hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
//         prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.9)),
//         suffixIcon: onToggleVisibility != null
//             ? IconButton(
//                 icon: Icon(
//                   obscureText ? Icons.visibility_off : Icons.visibility,
//                   color: Colors.white.withOpacity(0.9),
//                 ),
//                 onPressed: onToggleVisibility,
//               )
//             : null,
//         filled: true,
//         fillColor: Colors.white.withOpacity(0.15),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(15),
//           borderSide: BorderSide(
//             color: Colors.white.withOpacity(0.3),
//             width: 1,
//           ),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(15),
//           borderSide: const BorderSide(color: Colors.white, width: 2),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(15),
//           borderSide: BorderSide(
//             color: Colors.red.withOpacity(0.7),
//             width: 1.5,
//           ),
//         ),
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(15),
//           borderSide: BorderSide(color: Colors.red.withOpacity(0.9), width: 2),
//         ),
//         errorStyle: const TextStyle(color: Colors.redAccent),
//       ),
//       validator: validator,
//     );
//   }
// }

//after fix 3
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late VideoPlayerController _videoController;
  late Future<void> _initializeVideo;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.asset(
      'assets/videos/login_bg.mp4',
    );
    _initializeVideo = _videoController.initialize().then((_) {
      _videoController.setLooping(true);
      _videoController.setVolume(0.0);
      _videoController.play();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _videoController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _toggleLanguage() {
    final currentLocale = context.locale;
    if (currentLocale.languageCode == 'en') {
      context.setLocale(const Locale('ur'));
    } else {
      context.setLocale(const Locale('en'));
    }
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }
    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Password must contain at least one special character';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your name';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      final authService = Provider.of<AuthService>(context, listen: false);
      String? error;

      if (_isLogin) {
        error = await authService.signInWithEmail(
          _emailController.text.trim(),
          _passwordController.text,
        );
      } else {
        error = await authService.signUpWithEmail(
          _emailController.text.trim(),
          _passwordController.text,
          _nameController.text.trim(),
        );
      }

      if (error == null) {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(error)));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false, // Video stays fixed
      body: Container(
        width: double.infinity,
        height: double.infinity,
        child: Stack(
          children: [
            // FIXED VIDEO BACKGROUND
            Container(
              width: double.infinity,
              height: double.infinity,
              child: FutureBuilder(
                future: _initializeVideo,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Container(
                      color: Colors.green,
                      child: const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    );
                  }
                  return VideoPlayer(_videoController);
                },
              ),
            ),

            // Dark Overlay - FIXED
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.4),
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
            ),

            // SCROLLABLE CONTENT - Handles keyboard properly
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                // This bottom padding pushes content up when keyboard opens
                padding: EdgeInsets.only(
                  bottom: keyboardHeight > 0 ? keyboardHeight : 20,
                ),
                child: Column(
                  children: [
                    // Language Toggle Button
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: IconButton(
                              icon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    context.locale.languageCode == 'en'
                                        ? Icons.g_translate
                                        : Icons.language,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    context.locale.languageCode == 'en'
                                        ? '🇬🇧 EN'
                                        : '🇵🇰 اردو',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              onPressed: _toggleLanguage,
                              tooltip: 'Change Language',
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Transparent Glass Card
                    Container(
                      margin: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.05,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(28.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Logo
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.agriculture,
                                size: 55,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Title
                            const Text(
                              'AgroSmart',
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Subtitle
                            Text(
                              _isLogin
                                  ? 'login.welcome_back'.tr()
                                  : 'login.create_account'.tr(),
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                            const SizedBox(height: 35),

                            // Form Fields
                            Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  if (!_isLogin) ...[
                                    _buildTransparentTextField(
                                      controller: _nameController,
                                      label: 'login.full_name'.tr(),
                                      hint: 'login.name_hint'.tr(),
                                      icon: Icons.person,
                                      validator: _validateName,
                                    ),
                                    const SizedBox(height: 15),
                                  ],
                                  _buildTransparentTextField(
                                    controller: _emailController,
                                    label: 'login.email'.tr(),
                                    hint: 'login.email_hint'.tr(),
                                    icon: Icons.email,
                                    validator: _validateEmail,
                                  ),
                                  const SizedBox(height: 15),
                                  _buildTransparentTextField(
                                    controller: _passwordController,
                                    label: 'login.password'.tr(),
                                    hint: 'login.password_hint'.tr(),
                                    icon: Icons.lock,
                                    obscureText: _obscurePassword,
                                    onToggleVisibility: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                    validator: _validatePassword,
                                  ),
                                  if (!_isLogin) ...[
                                    const SizedBox(height: 15),
                                    _buildTransparentTextField(
                                      controller: _confirmPasswordController,
                                      label: 'login.confirm_password'.tr(),
                                      hint: 'login.confirm_password_hint'.tr(),
                                      icon: Icons.lock_outline,
                                      obscureText: _obscureConfirmPassword,
                                      onToggleVisibility: () {
                                        setState(() {
                                          _obscureConfirmPassword =
                                              !_obscureConfirmPassword;
                                        });
                                      },
                                      validator: _validateConfirmPassword,
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            const SizedBox(height: 35),

                            // Submit Button
                            authService.isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: _submit,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            15,
                                          ),
                                        ),
                                        elevation: 5,
                                      ),
                                      child: Text(
                                        _isLogin
                                            ? 'login.login_btn'.tr()
                                            : 'login.signup_btn'.tr(),
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),

                            const SizedBox(height: 15),

                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _isLogin = !_isLogin;
                                  _confirmPasswordController.clear();
                                });
                              },
                              child: Text(
                                _isLogin
                                    ? 'login.dont_have_account'.tr()
                                    : 'login.already_have_account'.tr(),
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Extra bottom space for better scrolling
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransparentTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    bool obscureText = false,
    VoidCallback? onToggleVisibility,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      style: const TextStyle(color: Colors.white, fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.9)),
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
        prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.9)),
        suffixIcon: onToggleVisibility != null
            ? IconButton(
                icon: Icon(
                  obscureText ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white.withOpacity(0.9),
                ),
                onPressed: onToggleVisibility,
              )
            : null,
        filled: true,
        fillColor: Colors.white.withOpacity(0.15),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.3),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.white, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: Colors.red.withOpacity(0.7),
            width: 1.5,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.red.withOpacity(0.9), width: 2),
        ),
        errorStyle: const TextStyle(color: Colors.redAccent),
      ),
      validator: validator,
    );
  }
}
