import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';

import '../models/video_consultation.dart';
import '../services/video_consultation_service.dart';
import '../widgets/queue_position_widget.dart';
import '../widgets/participant_preview_widget.dart';

class WaitingRoomScreen extends StatefulWidget {
  final VideoConsultation consultation;
  final QueuePosition queuePosition;

  const WaitingRoomScreen({
    Key? key,
    required this.consultation,
    required this.queuePosition,
  }) : super(key: key);

  @override
  State<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  StreamSubscription? _queuePositionSubscription;
  bool _isMuted = false;
  bool _isVideoEnabled = true;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _setupListeners();
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    _pulseController.repeat(reverse: true);
  }

  void _setupListeners() {
    final service = context.read<VideoConsultationService>();
    
    _queuePositionSubscription = service.queuePositionStream.listen((position) {
      if (position != null && position.position <= 1) {
        // Show notification that consultation is about to start
        _showConsultationReadyDialog();
      }
    });
  }

  void _showConsultationReadyDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.videocam, color: Colors.green),
            SizedBox(width: 8),
            Text('Ready to Start!'),
          ],
        ),
        content: const Text(
          'Your consultation is about to begin. The doctor will start the call shortly.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<VideoConsultationService>(
          builder: (context, service, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _buildQueuePositionCard(service),
                  const SizedBox(height: 32),
                  _buildVideoPreview(),
                  const SizedBox(height: 32),
                  _buildControlsSection(),
                  const SizedBox(height: 32),
                  _buildConsultationInfo(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _pulseAnimation.value,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.orange, width: 2),
                ),
                child: const Icon(
                  Icons.hourglass_empty,
                  size: 40,
                  color: Colors.orange,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        const Text(
          'Waiting Room',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Please wait while the doctor prepares for your consultation',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildQueuePositionCard(VideoConsultationService service) {
    return StreamBuilder<QueuePosition?>(
      stream: service.queuePositionStream,
      initialData: widget.queuePosition,
      builder: (context, snapshot) {
        final position = snapshot.data ?? widget.queuePosition;
        return QueuePositionWidget(
          queuePosition: position,
          consultation: widget.consultation,
        );
      },
    );
  }

  Widget _buildVideoPreview() {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue.shade100, Colors.blue.shade50],
          ),
        ),
        child: ParticipantPreviewWidget(
          isVideoEnabled: _isVideoEnabled,
          isMuted: _isMuted,
          participantName: widget.consultation.patientName,
          avatarUrl: widget.consultation.patientAvatarUrl,
        ),
      ),
    );
  }

  Widget _buildControlsSection() {
    return Column(
      children: [
        const Text(
          'Test your audio and video',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildControlButton(
              icon: _isMuted ? Icons.mic_off : Icons.mic,
              label: _isMuted ? 'Unmute' : 'Mute',
              isActive: !_isMuted,
              onTap: () => setState(() => _isMuted = !_isMuted),
            ),
            _buildControlButton(
              icon: _isVideoEnabled ? Icons.videocam : Icons.videocam_off,
              label: _isVideoEnabled ? 'Turn Off Video' : 'Turn On Video',
              isActive: _isVideoEnabled,
              onTap: () => setState(() => _isVideoEnabled = !_isVideoEnabled),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: isActive ? Colors.blue : Colors.red,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (isActive ? Colors.blue : Colors.red).withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 28,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildConsultationInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Consultation Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              icon: Icons.person,
              label: 'Doctor',
              value: widget.consultation.doctorName,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.schedule,
              label: 'Scheduled Time',
              value: _formatDateTime(widget.consultation.scheduledAt),
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.priority_high,
              label: 'Priority',
              value: widget.consultation.priority.displayName,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _leaveWaitingRoom(),
                icon: const Icon(Icons.exit_to_app),
                label: const Text('Leave Waiting Room'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Text(
          '$label: ',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(color: Colors.grey[700]),
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} '
           '${dateTime.hour.toString().padLeft(2, '0')}:'
           '${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _leaveWaitingRoom() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Waiting Room'),
        content: const Text(
          'Are you sure you want to leave the waiting room? '
          'You will lose your position in the queue.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final service = context.read<VideoConsultationService>();
              await service.cancelConsultation(widget.consultation.id);
              if (mounted) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Leave', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _queuePositionSubscription?.cancel();
    super.dispose();
  }
}
