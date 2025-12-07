import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

// --- MAIN DASHBOARD SCAFFOLD ---
class TrainerDashboard extends StatefulWidget {
  const TrainerDashboard({super.key});

  @override
  State<TrainerDashboard> createState() => _TrainerDashboardState();
}

// --- STATE CLASS ---
class _TrainerDashboardState extends State<TrainerDashboard> {
  int _currentIndex = 0;
  final String _trainerId = FirebaseAuth.instance.currentUser?.uid ?? '';

  // Pages for the Bottom Nav
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      TrainerHomeTab(trainerId: _trainerId), // Tab 1: Dashboard
      TrainerCalendarTab(trainerId: _trainerId), // Tab 2: Calendar & History
      TrainerLeaderboardTab(trainerId: _trainerId), // Tab 3: Leaderboard
      const TrainerProfileTab(), // Tab 4: Profile
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF1C1C1E), // Black
          unselectedItemColor: Colors.grey.shade400,
          showSelectedLabels: true,
          showUnselectedLabels: false,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_rounded),
              label: 'Calendar',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.leaderboard_rounded),
              label: 'Rank',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

// --- TAB 1: HOME / DASHBOARD ---
class TrainerHomeTab extends StatelessWidget {
  final String trainerId;
  const TrainerHomeTab({super.key, required this.trainerId});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Header with Name
          _buildHeader(context),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  // 2. Stats Card
                  _buildStatsCard(),

                  const SizedBox(height: 24),
                  // Week Schedule Removed

                  // 3. User List Header + Add Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Your Clients",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1C1C1E),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _showAddUserDialog(context),
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Color(0xFF1C1C1E),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 4. Users Stream List
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .where('trainerId', isEqualTo: trainerId)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return _buildEmptyState();
                      }

                      final users = snapshot.data!.docs;

                      return ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: users.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final userData =
                              users[index].data() as Map<String, dynamic>;
                          final userId = users[index].id;
                          return _buildUserCard(context, userData, userId);
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 100), // Bottom padding
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Hello,",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('trainers')
                    .doc(trainerId)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox();
                  final data = snapshot.data?.data() as Map<String, dynamic>?;
                  final name = data?['fullName'] ?? "Trainer";

                  // Get greeting based on time
                  final hour = DateTime.now().hour;
                  String greeting;
                  if (hour < 12) {
                    greeting = "Good Morning";
                  } else if (hour < 17) {
                    greeting = "Good Afternoon";
                  } else {
                    greeting = "Good Evening";
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        greeting,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1C1C1E),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('trainerId', isEqualTo: trainerId)
          .snapshots(),
      builder: (context, userSnapshot) {
        // Default to 1 to avoid division by zero if loading or empty,
        // but realistically report Actual count.
        int totalClients = 0;
        if (userSnapshot.hasData) {
          totalClients = userSnapshot.data!.docs.length;
        }

        return Row(
          children: [
            // Card 1: Workouts Allocated Today
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF9F85FF), // Primary Purple
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF9F85FF).withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('workouts')
                      .where('trainerId', isEqualTo: trainerId)
                      .snapshots(),
                  builder: (context, workoutSnapshot) {
                    if (!workoutSnapshot.hasData) {
                      return const Text(
                        "...",
                        style: TextStyle(color: Colors.white, fontSize: 20),
                      );
                    }

                    final now = DateTime.now();
                    final todayStr = DateFormat('yyyy-MM-dd').format(now);

                    // Filter unique users with workout for Today
                    final Set<String> usersWithWorkout = {};
                    for (var doc in workoutSnapshot.data!.docs) {
                      final data = doc.data() as Map<String, dynamic>;
                      final ts = data['scheduledDate'] as Timestamp?;
                      if (ts != null) {
                        if (DateFormat('yyyy-MM-dd').format(ts.toDate()) ==
                            todayStr) {
                          usersWithWorkout.add(data['assignedTo'] ?? '');
                        }
                      }
                    }
                    final assignedCount = usersWithWorkout.length;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.fitness_center,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "$assignedCount / $totalClients",
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Clients Allocated\nWorkout Today",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.9),
                            height: 1.2,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Card 2: Attendance Marked Today
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C1E), // Black
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('attendance')
                      .where('trainerId', isEqualTo: trainerId)
                      .snapshots(),
                  builder: (context, attendanceSnapshot) {
                    if (!attendanceSnapshot.hasData) {
                      return const Text(
                        "...",
                        style: TextStyle(color: Colors.white, fontSize: 20),
                      );
                    }

                    final now = DateTime.now();
                    final todayStr = DateFormat('yyyy-MM-dd').format(now);

                    // Filter unique users with attendance for Today
                    final Set<String> usersWithAttendance = {};
                    for (var doc in attendanceSnapshot.data!.docs) {
                      final data = doc.data() as Map<String, dynamic>;
                      // Check dateStr or Timestamp
                      bool isToday = false;
                      if (data['dateStr'] == todayStr) {
                        isToday = true;
                      } else {
                        final ts = data['date'] as Timestamp?;
                        if (ts != null &&
                            DateFormat('yyyy-MM-dd').format(ts.toDate()) ==
                                todayStr) {
                          isToday = true;
                        }
                      }

                      if (isToday) {
                        usersWithAttendance.add(data['userId'] ?? '');
                      }
                    }
                    final markedCount = usersWithAttendance.length;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_circle_outline,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "$markedCount / $totalClients",
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Clients Marked\nPresent Today",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.9),
                            height: 1.2,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildUserCard(
    BuildContext context,
    Map<String, dynamic> data,
    String userId,
  ) {
    return GestureDetector(
      onTap: () {
        // Navigate to User Detail Page
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TrainerUserDetailScreen(
              userId: userId,
              userName: data['fullName'] ?? 'Client',
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFB2D7FF), // Soft Blue
              radius: 24,
              child: Text(
                (data['fullName'] ?? "U")[0].toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFF1C1C1E),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['fullName'] ?? "Unknown",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Click to view history & assign",
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(Icons.people_outline, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text("No clients yet", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  void _showAddUserDialog(BuildContext context) {
    final emailController = TextEditingController();
    List<DocumentSnapshot> searchResults = [];
    bool isSearching = false;
    String? searchError;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                "Add New Client",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Search for a user by their email address to add them to your client list.",
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: emailController,
                      decoration: InputDecoration(
                        hintText: "Enter user email",
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.arrow_forward_rounded),
                          onPressed: () async {
                            if (emailController.text.trim().isEmpty) return;

                            setState(() {
                              isSearching = true;
                              searchError = null;
                              searchResults = [];
                            });

                            try {
                              // Search in the 'users' collection
                              final querySnapshot = await FirebaseFirestore
                                  .instance
                                  .collection('users')
                                  .where(
                                    'email',
                                    isEqualTo: emailController.text.trim(),
                                  )
                                  .get();

                              setState(() {
                                searchResults = querySnapshot.docs;
                                if (searchResults.isEmpty) {
                                  searchError = "No user found with that email";
                                }
                              });
                            } catch (e) {
                              setState(() {
                                searchError = "Error searching: $e";
                              });
                            } finally {
                              setState(() => isSearching = false);
                            }
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (isSearching)
                      const CircularProgressIndicator()
                    else if (searchError != null)
                      Text(
                        searchError!,
                        style: const TextStyle(color: Colors.red),
                      )
                    else if (searchResults.isNotEmpty)
                      ListView.separated(
                        shrinkWrap: true,
                        itemCount: searchResults.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (context, index) {
                          final user = searchResults[index];
                          final userData = user.data() as Map<String, dynamic>;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              child: Text(
                                (userData['fullName'] ?? "U")[0].toUpperCase(),
                              ),
                            ),
                            title: Text(userData['fullName'] ?? "Unknown"),
                            subtitle: Text(userData['email'] ?? ""),
                            trailing: TextButton(
                              onPressed: () async {
                                // Add logic: Update user's trainerId
                                await FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(user.id)
                                    .update({'trainerId': trainerId});

                                if (context.mounted) {
                                  Navigator.pop(context); // Close dialog
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Client added successfully!",
                                      ),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                }
                              },
                              child: const Text("Add"),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Close",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// --- SUB-PAGE: USER DETAIL & WORKOUT ASSIGNMENT ---
class TrainerUserDetailScreen extends StatefulWidget {
  final String userId;
  final String userName;

  const TrainerUserDetailScreen({
    super.key,
    required this.userId,
    required this.userName,
  });

  @override
  State<TrainerUserDetailScreen> createState() =>
      _TrainerUserDetailScreenState();
}

class _TrainerUserDetailScreenState extends State<TrainerUserDetailScreen> {
  late Stream<QuerySnapshot> _workoutStream;

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    // Initialize stream once to prevent reloading on setState
    _workoutStream = FirebaseFirestore.instance
        .collection('workouts')
        .where('assignedTo', isEqualTo: widget.userId)
        .where('trainerId', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFA),
        elevation: 0,
        leading: const BackButton(color: Color(0xFF1C1C1E)),
        title: Text(
          widget.userName,
          style: const TextStyle(
            color: Color(0xFF1C1C1E),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 1. Attendance & Status Section
          _buildAttendanceCard(),

          // 2. Calendar / History Strip (Live Dates)
          Container(
            height: 100,
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: 14, // Show next 2 weeks
              itemBuilder: (context, index) {
                final date = DateTime.now().add(Duration(days: index));
                final isSelected =
                    DateFormat('yyyy-MM-dd').format(date) ==
                    DateFormat('yyyy-MM-dd').format(_selectedDate);

                // Formatter for Day Name (M, T, W...)
                final weekDayName = [
                  "M",
                  "T",
                  "W",
                  "T",
                  "F",
                  "S",
                  "S",
                ][date.weekday - 1];

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDate = date;
                    });
                  },
                  child: Container(
                    width: 60,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF9F85FF)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : const Color(0xFFE5E7EB),
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: const Color(0xFF9F85FF).withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          weekDayName,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white.withOpacity(0.8)
                                : Colors.grey.shade400,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "${date.day}",
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF1C1C1E),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // 2. Title Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Assigned Workouts",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    // Logic to add workout for this user
                    _showAddWorkoutSheet(context);
                  },
                  child: const Text(
                    "+ Add Workout",
                    style: TextStyle(color: Color(0xFF9F85FF)),
                  ),
                ),
              ],
            ),
          ),

          // 3. Workout List Stream
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _workoutStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      "Error: ${snapshot.error}",
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final selectedStr = DateFormat(
                  'yyyy-MM-dd',
                ).format(_selectedDate);

                final workouts = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final ts = data['scheduledDate'] as Timestamp?;
                  if (ts == null) return false;
                  return DateFormat('yyyy-MM-dd').format(ts.toDate()) ==
                      selectedStr;
                }).toList();

                if (workouts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.fitness_center,
                          size: 48,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "No workouts for ${DateFormat('MMM d').format(_selectedDate)}",
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: workouts.length,
                  itemBuilder: (context, index) {
                    final wData =
                        workouts[index].data() as Map<String, dynamic>;
                    return _buildWorkoutItem(context, wData);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceCard() {
    final todayStr = DateTime.now().toIso8601String().split('T')[0];

    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Today's Attendance",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('attendance')
                .doc("${widget.userId}_$todayStr")
                .snapshots(),
            builder: (context, snapshot) {
              String currentStatus = 'none';
              if (snapshot.hasData && snapshot.data!.exists) {
                currentStatus = snapshot.data!.get('status');
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _attendanceButton(
                    "Present",
                    Colors.green,
                    currentStatus == 'present',
                  ),
                  _attendanceButton(
                    "Rest",
                    Colors.orange,
                    currentStatus == 'rest',
                  ),
                  _attendanceButton(
                    "Absent",
                    Colors.red,
                    currentStatus == 'absent',
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          // User Slot Display
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('daily_slots')
                .doc(todayStr)
                .snapshots(),
            builder: (context, snapshot) {
              String userSlot = "No Booking";
              if (snapshot.hasData && snapshot.data!.exists) {
                final data = snapshot.data!.data() as Map<String, dynamic>;
                for (final key in data.keys) {
                  final list = List.from(data[key] ?? []);
                  if (list.contains(widget.userId)) {
                    // Simple formatting
                    userSlot = key.replaceAll('_', ' ').capitalize();
                    break;
                  }
                }
              }
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.schedule, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text(
                      "Gym Slot: $userSlot",
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1C1C1E),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _attendanceButton(String label, Color color, bool isSelected) {
    return InkWell(
      onTap: () => _markAttendance(label.toLowerCase()),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? color : Colors.grey.shade600,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Future<void> _markAttendance(String status) async {
    final today = DateTime.now();
    final todayStr = today.toIso8601String().split('T')[0];

    await FirebaseFirestore.instance
        .collection('attendance')
        .doc("${widget.userId}_$todayStr")
        .set({
          'userId': widget.userId,
          'trainerId': FirebaseAuth.instance.currentUser!.uid,
          'date': FieldValue.serverTimestamp(),
          'dateStr': todayStr,
          'status': status,
        });
  }

  Widget _buildWorkoutItem(BuildContext context, Map<String, dynamic> data) {
    final bool isCompleted = data['isCompleted'] ?? false;
    final String? userNote = data['userNote'];
    final Timestamp? scheduledAt = data['scheduledDate'];
    String dateStr = "";
    if (scheduledAt != null) {
      dateStr = DateFormat('MMM d').format(scheduledAt.toDate());
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCompleted
              ? Colors.green.withOpacity(0.5)
              : const Color(0xFFF3F4F6),
          width: isCompleted ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? Colors.green.withOpacity(0.1)
                      : const Color(0xFFFFC062).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isCompleted
                      ? Icons.check_circle
                      : Icons.play_circle_outline_rounded,
                  color: isCompleted ? Colors.green : const Color(0xFFE08E00),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data['name'] ?? "Workout Name",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    if (dateStr.isNotEmpty)
                      Text(
                        "Scheduled: $dateStr",
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                      ),
                    Text(
                      data['description'] ?? "No description",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (userNote != null && userNote.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.comment, color: Color(0xFF9F85FF)),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text("Client Note"),
                        content: Text(userNote),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text("Close"),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  // Removed local _selectedDate field as it is now defined at class level

  // New method: Show workout sheet with pre-selected date

  void _showAddWorkoutSheet(BuildContext context) {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final linkController = TextEditingController();
    // _selectedDate is already set by the calendar interactive selection

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "New Workout",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Date Picker Button
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setState(() => _selectedDate = picked);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            color: Color(0xFF9F85FF),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            DateFormat(
                              'EEE, MMM d, yyyy',
                            ).format(_selectedDate),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: "Workout Name",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: descController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: "Instructions / Details",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: linkController,
                    decoration: InputDecoration(
                      labelText: "YouTube Link",
                      prefixIcon: const Icon(Icons.link),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (nameController.text.isNotEmpty) {
                          await FirebaseFirestore.instance
                              .collection('workouts')
                              .add({
                                'name': nameController.text,
                                'description': descController.text,
                                'videoLink': linkController.text,
                                'assignedTo': widget.userId,
                                'trainerId':
                                    FirebaseAuth.instance.currentUser!.uid,
                                'createdAt': FieldValue.serverTimestamp(),
                                'scheduledDate': Timestamp.fromDate(
                                  _selectedDate,
                                ),
                                'isCompleted': false,
                              });
                          if (context.mounted) Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1C1C1E),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text("Assign Workout"),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class TrainerCalendarTab extends StatefulWidget {
  final String trainerId;
  const TrainerCalendarTab({super.key, required this.trainerId});

  @override
  State<TrainerCalendarTab> createState() => _TrainerCalendarTabState();
}

class _TrainerCalendarTabState extends State<TrainerCalendarTab> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String? _selectedClientId; // To filter by client
  Map<DateTime, List<dynamic>> _events = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  // Fetch events for selected user
  Stream<QuerySnapshot> _getEventsStream() {
    if (_selectedClientId == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection('workouts')
        .where('assignedTo', isEqualTo: _selectedClientId)
        .snapshots();
  }

  List<dynamic> _getEventsForDay(DateTime day) {
    // Basic normalization to remove time
    final normalizedDay = DateTime(day.year, day.month, day.day);
    return _events[normalizedDay] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // 1. Client Selector
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where('trainerId', isEqualTo: widget.trainerId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const LinearProgressIndicator();

                final clients = snapshot.data!.docs.map((doc) {
                  return {
                    'id': doc.id,
                    'name': doc['fullName'] ?? 'Unknown User',
                  };
                }).toList();

                if (clients.isEmpty) return const Text("No clients to show.");

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _selectedClientId,
                      hint: const Text("Select a Client to View Calendar"),
                      items: clients.map((client) {
                        return DropdownMenuItem<String>(
                          value: client['id'] as String,
                          child: Text(
                            client['name'] as String,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedClientId = val;
                          _events = {}; // Reset events until new data comes
                        });
                      },
                    ),
                  ),
                );
              },
            ),
          ),

          if (_selectedClientId == null)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.person_search_rounded,
                      size: 64,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Select a client above to\nview their workout calendar",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _getEventsStream(),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    final docs = snapshot.data!.docs;
                    _events = {};
                    for (var doc in docs) {
                      final data = doc.data() as Map<String, dynamic>;
                      final ts = data['scheduledDate'] as Timestamp?;
                      if (ts != null) {
                        final date = ts.toDate();
                        final key = DateTime(date.year, date.month, date.day);
                        if (_events[key] == null) _events[key] = [];
                        _events[key]!.add(data);
                      }
                    }
                  }

                  return Column(
                    children: [
                      // Calendar
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: TableCalendar(
                          firstDay: DateTime(2023),
                          lastDay: DateTime(2030),
                          focusedDay: _focusedDay,
                          selectedDayPredicate: (day) =>
                              isSameDay(_selectedDay, day),
                          eventLoader: _getEventsForDay,
                          calendarFormat: CalendarFormat.month,
                          startingDayOfWeek: StartingDayOfWeek.monday,
                          headerStyle: const HeaderStyle(
                            formatButtonVisible: false,
                            titleCentered: true,
                            titleTextStyle: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          calendarStyle: CalendarStyle(
                            todayDecoration: BoxDecoration(
                              color: const Color(0xFF9F85FF).withOpacity(0.3),
                              shape: BoxShape.circle,
                            ),
                            selectedDecoration: const BoxDecoration(
                              color: Color(0xFF9F85FF),
                              shape: BoxShape.circle,
                            ),
                            markerDecoration: const BoxDecoration(
                              color: Color(0xFFFFC107),
                              shape: BoxShape.circle,
                            ), // Gold dots for events
                          ),
                          onDaySelected: (selectedDay, focusedDay) {
                            setState(() {
                              _selectedDay = selectedDay;
                              _focusedDay = focusedDay;
                            });
                          },
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Event List
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(32),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 20,
                                offset: Offset(0, -5),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Activities for ${DateFormat('MMM d').format(_selectedDay ?? DateTime.now())}",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Expanded(
                                child: Builder(
                                  builder: (context) {
                                    final events = _getEventsForDay(
                                      _selectedDay ?? DateTime.now(),
                                    );
                                    if (events.isEmpty) {
                                      return Center(
                                        child: Text(
                                          "No workouts assigned",
                                          style: TextStyle(
                                            color: Colors.grey.shade400,
                                          ),
                                        ),
                                      );
                                    }
                                    return ListView.builder(
                                      itemCount: events.length,
                                      itemBuilder: (context, index) {
                                        final event =
                                            events[index]
                                                as Map<String, dynamic>;
                                        final isCompleted =
                                            event['isCompleted'] ?? false;
                                        return Container(
                                          margin: const EdgeInsets.only(
                                            bottom: 12,
                                          ),
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFAFAFA),
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                            border: Border.all(
                                              color: isCompleted
                                                  ? Colors.green.withOpacity(
                                                      0.3,
                                                    )
                                                  : Colors.grey.shade200,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.all(
                                                  8,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: isCompleted
                                                      ? Colors.green
                                                            .withOpacity(0.1)
                                                      : Colors.orange
                                                            .withOpacity(0.1),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  isCompleted
                                                      ? Icons.check
                                                      : Icons.fitness_center,
                                                  size: 16,
                                                  color: isCompleted
                                                      ? Colors.green
                                                      : Colors.orange,
                                                ),
                                              ),
                                              const SizedBox(width: 16),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      event['name'] ??
                                                          'Workout',
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    Text(
                                                      isCompleted
                                                          ? "Completed"
                                                          : "Pending",
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: isCompleted
                                                            ? Colors.green
                                                            : Colors.grey,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// --- TAB 3: LEADERBOARD ---
class TrainerLeaderboardTab extends StatelessWidget {
  final String trainerId;
  const TrainerLeaderboardTab({super.key, required this.trainerId});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            child: const Column(
              children: [
                Text(
                  "Team Leaderboard",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Your top performing clients",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where('trainerId', isEqualTo: trainerId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final users = snapshot.data!.docs.map((doc) {
                  final d = doc.data() as Map<String, dynamic>;
                  return {
                    'name': d['fullName'] ?? 'Unknown',
                    'score': d['totalWorkoutsCompleted'] ?? 0,
                    'streak': d['currentStreak'] ?? 0,
                    'id': doc.id,
                  };
                }).toList();

                // Sort
                users.sort(
                  (a, b) => (b['score'] as int).compareTo(a['score'] as int),
                );

                if (users.isEmpty) {
                  return const Center(child: Text("No clients yet."));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    final rank = index + 1;
                    Color? rankColor;
                    if (rank == 1) {
                      rankColor = const Color(0xFFFFD700);
                    } else if (rank == 2)
                      rankColor = const Color(0xFFC0C0C0);
                    else if (rank == 3)
                      rankColor = const Color(0xFFCD7F32);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: rankColor ?? Colors.grey.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            "#$rank",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: rankColor != null
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                        ),
                        title: Text(
                          user['name'] as String,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text("🔥 ${user['streak']} Day Streak"),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            "${user['score']} WO",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// --- TAB 3: PROFILE ---
// --- TAB 3: PROFILE ---
class TrainerProfileTab extends StatefulWidget {
  const TrainerProfileTab({super.key});

  @override
  State<TrainerProfileTab> createState() => _TrainerProfileTabState();
}

class _TrainerProfileTabState extends State<TrainerProfileTab> {
  final User? user = FirebaseAuth.instance.currentUser;
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();

  bool _isEditing = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    if (user == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('trainers')
          .doc(user!.uid)
          .get();

      if (doc.exists && mounted) {
        final data = doc.data() as Map<String, dynamic>;
        _nameController.text = data['fullName'] ?? '';
        _emailController.text = data['email'] ?? '';
        _mobileController.text = data['mobile'] ?? '';
      }
    } catch (e) {
      debugPrint("Error loading profile: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance
          .collection('trainers')
          .doc(user!.uid)
          .update({
            'fullName': _nameController.text.trim(),
            'mobile': _mobileController.text.trim(),
            // Email is usually not editable in simple update without re-auth
          });

      setState(() => _isEditing = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile updated successfully"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error updating profile: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && !_isEditing) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 20),
                // Avatar
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF9F85FF).withOpacity(0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: const Color(0xFF1C1C1E),
                        child: Text(
                          (_nameController.text.isNotEmpty)
                              ? _nameController.text[0].toUpperCase()
                              : "T",
                          style: const TextStyle(
                            fontSize: 48,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    if (_isEditing)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF9F85FF),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                          ),
                          child: const Icon(
                            Icons.edit,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 32),

                // Header Row (Title + Edit/Save Button)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "My Profile",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _isEditing
                          ? _saveProfile
                          : () {
                              setState(() => _isEditing = true);
                            },
                      icon: Icon(
                        _isEditing ? Icons.check : Icons.edit_rounded,
                        size: 20,
                      ),
                      label: Text(
                        _isEditing ? "Save Changes" : "Edit Profile",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF9F85FF),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        backgroundColor: const Color(
                          0xFF9F85FF,
                        ).withOpacity(0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Fields
                _buildProfileField(
                  "Full Name",
                  _nameController,
                  Icons.person_outline,
                ),
                const SizedBox(height: 16),
                _buildProfileField(
                  "Email Address",
                  _emailController,
                  Icons.email_outlined,
                  isReadOnly: true,
                ),
                const SizedBox(height: 16),
                _buildProfileField(
                  "Mobile Number",
                  _mobileController,
                  Icons.phone_outlined,
                  inputType: TextInputType.phone,
                ),

                const SizedBox(height: 48),

                // Logout
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await FirebaseAuth.instance.signOut();
                      if (context.mounted) {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/login',
                          (route) => false,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.red,
                      elevation: 0,
                      side: BorderSide(color: Colors.red.shade100),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text(
                      "Log Out",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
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
    );
  }

  Widget _buildProfileField(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType inputType = TextInputType.text,
    bool isReadOnly = false,
  }) {
    final bool canEdit = _isEditing && !isReadOnly;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF6B7280),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: canEdit ? Colors.white : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            enabled: _isEditing,
            keyboardType: inputType,
            validator: (value) =>
                value!.isEmpty ? "$label cannot be empty" : null,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: Colors.grey.shade400),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
