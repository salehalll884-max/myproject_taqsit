import 'package:flutter/material.dart';

class SliverAppBarDashboard extends StatelessWidget {
  final String userName;
  final double balance; // الراتب أو الرصيد الحالي
  final int creditScore; // مؤشر الثقة والائتمان
  final double nextInstallment;
  final String dueDate;
  final bool isOverdue;

  const SliverAppBarDashboard({
    super.key,
    required this.userName,
    required this.balance,
    required this.creditScore,
    required this.nextInstallment,
    required this.dueDate,
    this.isOverdue = false,
  });

  @override
  Widget build(BuildContext context) {
    // Color statusColor = isOverdue ? Colors.redAccent : Colors.greenAccent;

    return SliverAppBar(
      expandedHeight: 250.0,
      pinned: true,
      elevation: 0,
      backgroundColor: const Color(0xFF673AB7),
      title: _buildStaticHeader(),
      // actions: [_buildNotificationIcon(), const SizedBox(width: 10)],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF512DA8), Color(0xFF7E57C2)],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildEfficiencyScore(creditScore), // استدعاء مؤشر الثقة المحدث
              const SizedBox(height: 15),
              const Text(
                "الرصيد الحالي",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontFamily: 'cairo',
                ),
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "${balance.toStringAsFixed(2)} ", // عرض الرصيد
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    "ريال",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontFamily: 'cairo',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 50),
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.center,
              //   children: [
              //     _buildChip(icon: Icons.calendar_month, label: "الموعد: $dueDate", iconColor: isOverdue ? Colors.orange : Colors.white, bgColor: isOverdue ? Colors.red.withOpacity(0.3) : Colors.white.withOpacity(0.15)),
              //     const SizedBox(width: 10),
              //     _buildChip(icon: Icons.payment_rounded, label: "القسط: $nextInstallment", iconColor: statusColor, bgColor: Colors.white.withOpacity(0.15)),
              //   ],
              // ),
              // const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEfficiencyScore(int points) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.amber.withOpacity(0.2),
      borderRadius: BorderRadius.circular(15),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.stars_rounded, color: Colors.amber, size: 18),
        const SizedBox(width: 6),
        Text(
          "$points مؤشر الثقة والائتمان",
          style: const TextStyle(
            color: Colors.amber,
            fontWeight: FontWeight.bold,
            fontSize: 13,
            fontFamily: 'cairo',
          ),
        ),
      ],
    ),
  );

  Widget _buildStaticHeader() => Row(
    children: [
      CircleAvatar(
        radius: 18,
        backgroundColor: Colors.white24,
        child: Text(
          userName.isNotEmpty ? userName[0].toUpperCase() : "؟",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      const SizedBox(width: 10),
      Text(
        userName,
        style: const TextStyle(
          fontSize: 15,
          color: Colors.white,
          fontFamily: 'cairo',
        ),
      ),
    ],
  );

  // Widget _buildNotificationIcon() => const Padding(
  //   padding: EdgeInsets.only(top: 8),
  //   child: Badge(
  //     label: Text("1"),
  //     child: Icon(Icons.notifications_none_outlined, color: Colors.white),
  //   ),
  // );

  // Widget _buildChip({required IconData icon, required String label, required Color iconColor, required Color bgColor}) => Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  //       decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)),
  //       child: Row(children: [Icon(icon, color: iconColor, size: 16), const SizedBox(width: 6), Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontFamily: 'cairo'))]),
  //     );
}
