import 'package:flutter/material.dart';
import 'package:mohan/utils/app_teststyle.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    // final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Community', style: AppTextStyle.h2),
          bottom: TabBar(
            indicatorColor: primaryColor,
            labelColor: primaryColor,
            unselectedLabelColor: Colors.grey,
            tabs: const [
              Tab(text: 'CHATS'),
              Tab(text: 'STATUS'),
              Tab(text: 'CALLS'),
            ],
          ),
        ),
        body: const TabBarView(children: [ChatsTab(), StatusTab(), CallsTab()]),
        floatingActionButton: FloatingActionButton(
          onPressed: () {},
          backgroundColor: primaryColor,
          child: const Icon(Icons.message, color: Colors.white),
        ),
      ),
    );
  }
}

// --- CHATS TAB ---
class ChatsTab extends StatelessWidget {
  const ChatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 10, // Mock data
      itemBuilder: (context, index) {
        return ListTile(
          leading: const CircleAvatar(
            radius: 25,
            backgroundImage: NetworkImage(
              'https://placehold.co/100x100/E0E0E0/B0B0B0?text=User',
            ),
          ),
          title: Text('Chat User ${index + 1}', style: AppTextStyle.bodyLarge),
          subtitle: Text(
            'This is the last message...',
            style: AppTextStyle.bodyMedium,
          ),
          trailing: Text('10:3$index AM', style: AppTextStyle.bodySmall),
        );
      },
    );
  }
}

// --- STATUS TAB ---
class StatusTab extends StatelessWidget {
  const StatusTab({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // My Status
          ListTile(
            leading: Stack(
              children: [
                const CircleAvatar(
                  radius: 25,
                  backgroundImage: NetworkImage(
                    'https://placehold.co/100x100/E0E0E0/B0B0B0?text=You',
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: primaryColor,
                    child: const Icon(Icons.add, size: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
            title: Text('My Status', style: AppTextStyle.bodyLarge),
            subtitle: Text(
              'Tap to add status update',
              style: AppTextStyle.bodyMedium,
            ),
          ),
          // Recent updates header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Recent Updates',
              style: AppTextStyle.bodyMedium.copyWith(color: Colors.grey[600]),
            ),
          ),
          // Horizontal Story List
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: 5, // Mock data
              itemBuilder: (context, index) {
                return Container(
                  width: 80,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: primaryColor, width: 3),
                        ),
                        child: const CircleAvatar(
                          radius: 28,
                          backgroundImage: NetworkImage(
                            'https://placehold.co/100x100/E0E0E0/B0B0B0?text=User',
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'User ${index + 1}',
                        style: AppTextStyle.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// --- CALLS TAB ---
class CallsTab extends StatelessWidget {
  const CallsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 5, // Mock data
      itemBuilder: (context, index) {
        bool isMissedCall = index % 3 == 0;
        return ListTile(
          leading: const CircleAvatar(
            radius: 25,
            backgroundImage: NetworkImage(
              'https://placehold.co/100x100/E0E0E0/B0B0B0?text=User',
            ),
          ),
          title: Text(
            'Call User ${index + 1}',
            style: AppTextStyle.withColor(
              AppTextStyle.bodyLarge,
              isMissedCall
                  ? Colors.red
                  : Theme.of(context).textTheme.bodyLarge!.color!,
            ),
          ),
          subtitle: Text(
            'Today, 11:4$index AM',
            style: AppTextStyle.bodyMedium,
          ),
          trailing: Icon(
            index % 2 == 0 ? Icons.videocam : Icons.call,
            color: Theme.of(context).primaryColor,
          ),
        );
      },
    );
  }
}
