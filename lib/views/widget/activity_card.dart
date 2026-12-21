import 'package:flutter/material.dart';
import '../../models/activity_model.dart';
import 'package:intl/intl.dart';
import '../pages/Activtity/activity_detail_page.dart';

class ActivityCard extends StatelessWidget {
  final ActivityModel activity;

  const ActivityCard({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    String timeRange = "${DateFormat('HH:mm').format(activity.start_time)} - "
                      "${DateFormat('HH:mm').format(activity.end_time)}";

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          // FITUR: Kalau sudah done, onTap jadi null (gak bisa diklik)
          onTap: activity.isDone ? null : () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ActivityDetailPage(activity: activity)),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Garis aksen biru (bisa dibuat pudar kalau sudah done)
                Container(
                  width: 4, 
                  height: 45, 
                  decoration: BoxDecoration(
                    color: activity.isDone ? Colors.grey.shade400 : const Color(0xFF0056b3), 
                    borderRadius: BorderRadius.circular(2)
                  )
                ),
                const SizedBox(width: 15),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        timeRange, 
                        style: TextStyle(
                          color: activity.isDone ? Colors.grey : Colors.grey.shade600, 
                          fontSize: 13, 
                          fontWeight: FontWeight.w500
                        )
                      ),
                      const SizedBox(height: 4),
                      Text(
                        activity.activity_name, 
                        style: TextStyle(
                          fontWeight: FontWeight.bold, 
                          fontSize: 16,
                          // FITUR: Garis coret kalau done
                          decoration: activity.isDone ? TextDecoration.lineThrough : null,
                          color: activity.isDone ? Colors.grey : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // FITUR: Ganti icon jadi centang kalau sudah done
                Icon(
                  activity.isDone ? Icons.check_circle : Icons.notifications_none, 
                  size: 20, 
                  color: activity.isDone ? Colors.green : Colors.grey
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}