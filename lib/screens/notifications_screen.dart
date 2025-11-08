import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final User? _user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    if (_user != null) {
      _createWelcomeNotificationIfNeeded();
    }
  }

  Future<void> _createWelcomeNotificationIfNeeded() async {
    try {
      if (_user == null) return;

      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: _user!.uid)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        await _firestore.collection('notifications').add({
          'userId': _user!.uid,
          'title': 'Welcome to Our App!',
          'body':
              'Thanks for joining — this is your notifications center where you\'ll receive important updates.',
          'createdAt': FieldValue.serverTimestamp(),
          'isRead': false,
        });
      }
    } catch (e) {
      // Silently ignore; optional: log to crash reporting
    }
  }

  Future<void> _markAsRead(DocumentReference reference) async {
    try {
      await reference.update({'isRead': true});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Marked as read'), duration: Duration(seconds: 1)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to mark as read'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _markAllAsRead(List<QueryDocumentSnapshot> docs) async {
    try {
      final batch = _firestore.batch();
      for (var doc in docs) {
        final data = doc.data() as Map<String, dynamic>;
        if (data['isRead'] == false) batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All notifications marked as read'), duration: Duration(seconds: 1)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to mark all as read'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) {
      return const Scaffold(
        body: Center(child: Text('Please log in to view notifications')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          StreamBuilder<QuerySnapshot>(
            stream: _firestore
                .collection('notifications')
                .where('userId', isEqualTo: _user!.uid)
                .where('isRead', isEqualTo: false)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                return IconButton(
                  icon: const Icon(Icons.done_all),
                  tooltip: 'Mark all as read',
                  onPressed: () => _markAllAsRead(snapshot.data!.docs),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('notifications')
            .where('userId', isEqualTo: _user!.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error loading notifications: ${snapshot.error}'));
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('You have no notifications yet.'));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final Timestamp? ts = data['createdAt'] as Timestamp?;
              final date = ts?.toDate();
              final formattedDate = date != null ? DateFormat('MMM d, y h:mm a').format(date) : '';
              final bool isRead = data['isRead'] == true;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: ListTile(
                  leading: Icon(
                    isRead ? Icons.notifications_none : Icons.notifications_active,
                    color: isRead ? Colors.grey : Colors.blue,
                  ),
                  title: Text(
                    data['title'] ?? 'No title',
                    style: TextStyle(fontWeight: isRead ? FontWeight.normal : FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['body'] ?? ''),
                      const SizedBox(height: 6),
                      Text(formattedDate, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                  isThreeLine: true,
                  onTap: () {
                    // Open the details dialog immediately for best UX.
                    // Marking as read is done in the background (fire-and-forget)
                    // so the user sees details without waiting for the DB write.
                    if (!isRead) {
                      _markAsRead(doc.reference);
                    }
                    showDialog<void>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(data['title'] ?? 'No title'),
                        content: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(data['body'] ?? ''),
                              const SizedBox(height: 8),
                              Text(formattedDate, style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
