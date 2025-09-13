import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:projecttask/models/interview_model.dart';
import 'package:projecttask/providers/auth_provider.dart';
import 'package:projecttask/providers/submission_provider.dart';
import 'package:projecttask/screens/candidate/video_recording_screen.dart';

class CandidateInterviewScreen extends StatefulWidget {
  final InterviewModel interview;

  const CandidateInterviewScreen({super.key, required this.interview});

  @override
  State<CandidateInterviewScreen> createState() => _CandidateInterviewScreenState();
}

class _CandidateInterviewScreenState extends State<CandidateInterviewScreen> {
  @override
  void initState() {
    super.initState();
    // Load existing submission when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadExistingSubmission();
    });
  }

  Future<void> _loadExistingSubmission() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    final submissionProvider = context.read<SubmissionProvider>();
    await submissionProvider.loadSubmission(widget.interview.id, user.uid);

    if (submissionProvider.currentSubmission == null) {
      // Initialize answers if no existing submission
      submissionProvider.initializeAnswers(widget.interview.questions);
    }
  }

  Future<void> _recordVideo(int questionIndex) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => VideoRecordingScreen(
          question: widget.interview.questions[questionIndex],
          questionIndex: questionIndex,
          interviewId: widget.interview.id,
          candidateId: user.uid,
        ),
      ),
    );

    if (result != null && mounted) {
      final submissionProvider = context.read<SubmissionProvider>();
      submissionProvider.updateAnswer(questionIndex, result);
      await _saveDraft();
    }
  }

  Future<void> _saveDraft() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    final submissionProvider = context.read<SubmissionProvider>();
    
    try {
      await submissionProvider.saveDraft(
        interviewId: widget.interview.id,
        user: user,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving draft: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _viewVideo(String videoUrl, String question, int questionIndex) {
    showDialog(
      context: context,
      builder: (context) => VideoViewDialog(
        videoUrl: videoUrl,
        question: question,
        questionIndex: questionIndex,
      ),
    );
  }

  Future<void> _submitInterview() async {
    final submissionProvider = context.read<SubmissionProvider>();
    
    if (!submissionProvider.canSubmit) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Incomplete Interview'),
          content: Text(
            'You have ${submissionProvider.answers.length - submissionProvider.completedAnswersCount} unanswered questions. '
            'Please record all answers before submitting.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit Interview'),
        content: const Text(
          'Are you sure you want to submit this interview? '
          'You won\'t be able to make changes after submission.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              try {
                await submissionProvider.submitInterview();
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Interview submitted successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error submitting interview: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SubmissionProvider>(
      builder: (context, submissionProvider, child) {
        if (submissionProvider.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final answers = submissionProvider.answers;
        final completedAnswers = submissionProvider.completedAnswersCount;
        final progress = submissionProvider.progress;
        final isReviewed = submissionProvider.currentSubmission?.isReviewed ?? false;

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.interview.title),
            actions: [
              if (submissionProvider.canSubmit && !isReviewed)
                TextButton(
                  onPressed: _submitInterview,
                  child: const Text('SUBMIT'),
                ),
            ],
          ),
          body: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.interview.description,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.grey[300],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '$completedAnswers/${answers.length}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Questions answered',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: answers.length,
                  itemBuilder: (context, index) {
                    final answer = answers[index];
                    final isAnswered = answer.videoUrl.isNotEmpty;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor: isAnswered ? Colors.green : Colors.grey,
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    answer.question,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                if (isAnswered)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'Recorded',
                                      style: TextStyle(
                                        color: Colors.green,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                const Spacer(),
                                if (isAnswered) ...[
                                  OutlinedButton.icon(
                                    onPressed: () => _viewVideo(answer.videoUrl, answer.question, index),
                                    icon: const Icon(Icons.play_arrow),
                                    label: const Text('View'),
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(color: Theme.of(context).primaryColor),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                ElevatedButton.icon(
                                  onPressed: isReviewed ? null : () => _recordVideo(index),
                                  icon: Icon(isAnswered ? Icons.videocam : Icons.videocam_outlined),
                                  label: Text(isAnswered ? 'Re-record' : 'Record'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isAnswered ? null : Theme.of(context).primaryColor,
                                    foregroundColor: isAnswered ? null : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class VideoViewDialog extends StatefulWidget {
  final String videoUrl;
  final String question;
  final int questionIndex;

  const VideoViewDialog({
    super.key,
    required this.videoUrl,
    required this.question,
    required this.questionIndex,
  });

  @override
  State<VideoViewDialog> createState() => _VideoViewDialogState();
}

class _VideoViewDialogState extends State<VideoViewDialog> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await _controller!.initialize();
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading video: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Question ${widget.questionIndex + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Question text
            Container(
              padding: const EdgeInsets.all(16),
              child: Text(
                widget.question,
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),

            // Video player
            Expanded(
              child: Container(
                color: Colors.black,
                child: _isInitialized && _controller != null
                    ? Stack(
                        children: [
                          Center(
                            child: AspectRatio(
                              aspectRatio: _controller!.value.aspectRatio,
                              child: VideoPlayer(_controller!),
                            ),
                          ),
                          Center(
                            child: FloatingActionButton(
                              onPressed: () {
                                if (_controller!.value.isPlaying) {
                                  _controller!.pause();
                                } else {
                                  _controller!.play();
                                }
                                setState(() {});
                              },
                              backgroundColor: Colors.black54,
                              child: Icon(
                                _controller!.value.isPlaying ? Icons.pause : Icons.play_arrow,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 16,
                            left: 16,
                            right: 16,
                            child: VideoProgressIndicator(
                              _controller!,
                              allowScrubbing: true,
                              colors: const VideoProgressColors(
                                playedColor: Colors.white,
                                backgroundColor: Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      )
                    : const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
              ),
            ),

            // Bottom padding
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}