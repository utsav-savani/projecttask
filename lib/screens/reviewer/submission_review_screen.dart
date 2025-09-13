import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:projecttask/models/submission_model.dart';
import 'package:projecttask/providers/auth_provider.dart';
import 'package:projecttask/services/firestore_service.dart';

class SubmissionReviewScreen extends StatefulWidget {
  final SubmissionModel submission;

  const SubmissionReviewScreen({super.key, required this.submission});

  @override
  State<SubmissionReviewScreen> createState() => _SubmissionReviewScreenState();
}

class _SubmissionReviewScreenState extends State<SubmissionReviewScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final PageController _pageController = PageController();
  final List<TextEditingController> _commentControllers = [];
  final List<TextEditingController> _scoreControllers = [];
  final TextEditingController _overallCommentsController = TextEditingController();
  
  VideoPlayerController? _videoPlayerController;
  int _currentQuestionIndex = 0;
  bool _isLoading = false;
  bool _hasChanges = false;
  
  late List<AnswerModel> _answers;

  @override
  void initState() {
    super.initState();
    _answers = List.from(widget.submission.answers);
    
    for (int i = 0; i < _answers.length; i++) {
      _commentControllers.add(
        TextEditingController(text: _answers[i].comments ?? ''),
      );
      _scoreControllers.add(
        TextEditingController(text: _answers[i].score?.toString() ?? ''),
      );
    }
    
    _overallCommentsController.text = widget.submission.reviewerComments ?? '';
    
    if (_answers.isNotEmpty && _answers[0].videoUrl.isNotEmpty) {
      _initializeVideo(_answers[0].videoUrl);
    }
  }

  @override
  void dispose() {
    _videoPlayerController?.dispose();
    _pageController.dispose();
    for (final controller in _commentControllers) {
      controller.dispose();
    }
    for (final controller in _scoreControllers) {
      controller.dispose();
    }
    _overallCommentsController.dispose();
    super.dispose();
  }

  Future<void> _initializeVideo(String videoUrl) async {
    // First, dispose and nullify the old controller
    if (_videoPlayerController != null) {
      final oldController = _videoPlayerController;
      _videoPlayerController = null;
      if (mounted) {
        setState(() {}); // Update UI to remove old video player
      }
      await oldController!.dispose();
    }

    try {
      final newController = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
      await newController.initialize();
      
      // Only set the controller if the widget is still mounted
      if (mounted) {
        setState(() {
          _videoPlayerController = newController;
        });
      } else {
        // Dispose the controller if widget was unmounted during initialization
        await newController.dispose();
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

  void _onQuestionChanged(int index) async {
    setState(() {
      _currentQuestionIndex = index;
    });
    
    if (_answers[index].videoUrl.isNotEmpty) {
      await _initializeVideo(_answers[index].videoUrl);
    } else {
      // Dispose video player if no video for this question
      if (_videoPlayerController != null) {
        final oldController = _videoPlayerController;
        _videoPlayerController = null;
        setState(() {});
        await oldController!.dispose();
      }
    }
  }

  void _onScoreChanged(int questionIndex, String score) {
    try {
      final numScore = double.parse(score);
      if (numScore >= 0 && numScore <= 10) {
        _answers[questionIndex] = _answers[questionIndex].copyWith(score: numScore);
        _hasChanges = true;
        setState(() {});
      }
    } catch (e) {
      // Invalid score format
    }
  }

  void _onCommentChanged(int questionIndex, String comment) {
    _answers[questionIndex] = _answers[questionIndex].copyWith(comments: comment);
    _hasChanges = true;
  }

  Future<void> _saveReview() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final validScores = _answers
          .where((answer) => answer.score != null)
          .map((answer) => answer.score!)
          .toList();

      final overallScore = validScores.isNotEmpty
          ? validScores.reduce((a, b) => a + b) / validScores.length
          : null;

      final updatedSubmission = SubmissionModel(
        id: widget.submission.id,
        interviewId: widget.submission.interviewId,
        candidateId: widget.submission.candidateId,
        candidateName: widget.submission.candidateName,
        candidateEmail: widget.submission.candidateEmail,
        answers: _answers,
        submittedAt: widget.submission.submittedAt,
        status: SubmissionStatus.reviewed,
        overallScore: overallScore,
        reviewerComments: _overallCommentsController.text.trim().isEmpty
            ? null
            : _overallCommentsController.text.trim(),
        reviewedBy: user.uid,
        reviewedAt: DateTime.now(),
      );

      await _firestoreService.updateSubmission(updatedSubmission);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Review saved successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving review: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Calculate scoring progress
    final scoredAnswers = _answers.where((a) => a.score != null).toList();
    final allQuestionsScored = _answers.every((a) => a.score != null);

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final dialogResult = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Unsaved Changes'),
              content: const Text('You have unsaved changes. Do you want to save before leaving?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Discard'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, true);
                    _saveReview();
                  },
                  child: const Text('Save'),
                ),
              ],
            ),
          );
          if (dialogResult == true) {
            _saveReview();
          }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Review - ${widget.submission.candidateName}'),
        ),
        body: Column(
          children: [
            // Video and Question Section
            Expanded(
              child: Column(
                children: [
                  _buildVideoSection(),
                  _buildQuestionTabs(),
                  Expanded(
                    child: _buildQuestionReviewSection(),
                  ),
                ],
              ),
            ),
            
            // Bottom Save Section - Always Visible
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _saveReview,
                      icon: _isLoading 
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : allQuestionsScored 
                              ? const Icon(Icons.check_circle, color: Colors.white)
                              : const Icon(Icons.save, color: Colors.white),
                      label: Text(
                        _isLoading 
                            ? 'Saving...' 
                            : 'Save Review (${scoredAnswers.length}/${_answers.length} scored)',
                        style: const TextStyle(fontSize: 16, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: allQuestionsScored 
                            ? Theme.of(context).primaryColor 
                            : Theme.of(context).primaryColor.withValues(alpha: 0.8),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 52),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoSection() {
    final answer = _answers[_currentQuestionIndex];
    
    if (answer.videoUrl.isEmpty) {
      return Container(
        height: 200,
        color: Colors.grey[200],
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.videocam_off, size: 48, color: Colors.grey),
              SizedBox(height: 8),
              Text(
                'No video recorded for this question',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    if (_videoPlayerController == null || !_videoPlayerController!.value.isInitialized) {
      return Container(
        height: 200,
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    // Double-check controller is still valid before rendering
    final controller = _videoPlayerController;
    if (controller == null || !controller.value.isInitialized) {
      return Container(
        height: 200,
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }
    
    return Container(
      height: 200,
      color: Colors.black,
      child: Stack(
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: controller.value.aspectRatio,
              child: VideoPlayer(controller),
            ),
          ),
          Center(
            child: FloatingActionButton(
              mini: true,
              onPressed: () {
                if (controller.value.isPlaying) {
                  controller.pause();
                } else {
                  controller.play();
                }
                setState(() {});
              },
              backgroundColor: Colors.black54,
              child: Icon(
                controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          Positioned(
            bottom: 8,
            left: 8,
            right: 8,
            child: VideoProgressIndicator(
              controller,
              allowScrubbing: true,
              colors: const VideoProgressColors(
                playedColor: Colors.white,
                backgroundColor: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionTabs() {
    return Container(
      height: 50,
      color: Colors.grey[100],
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: _answers.length,
        itemBuilder: (context, index) {
          final isSelected = index == _currentQuestionIndex;
          final hasVideo = _answers[index].videoUrl.isNotEmpty;
          final hasScore = _answers[index].score != null;
          
          return GestureDetector(
            onTap: () {
              _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? Theme.of(context).primaryColor : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: hasScore 
                      ? Colors.green 
                      : (hasVideo ? Colors.orange : Colors.grey[300]!),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Q${index + 1}',
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                  if (hasScore) ...[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.check_circle,
                      size: 14,
                      color: isSelected ? Colors.white : Colors.green,
                    ),
                  ] else if (hasVideo) ...[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.videocam,
                      size: 14,
                      color: isSelected ? Colors.white : Colors.orange,
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuestionReviewSection() {
    return PageView.builder(
      controller: _pageController,
      onPageChanged: _onQuestionChanged,
      itemCount: _answers.length,
      itemBuilder: (context, index) {
        return _buildQuestionReviewPage(index);
      },
    );
  }

  Widget _buildQuestionReviewPage(int questionIndex) {
    final answer = _answers[questionIndex];
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: Theme.of(context).primaryColor,
                        child: Text(
                          '${questionIndex + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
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
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Score and Comments in same row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Score Field
              SizedBox(
                width: 100,
                child: TextFormField(
                  controller: _scoreControllers[questionIndex],
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Score',
                    hintText: '0-10',
                    border: OutlineInputBorder(),
                    suffixText: '/10',
                  ),
                  onChanged: (value) => _onScoreChanged(questionIndex, value),
                ),
              ),
              const SizedBox(width: 16),
              
              // Comments Field
              Expanded(
                child: TextFormField(
                  controller: _commentControllers[questionIndex],
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Comments for this answer',
                    hintText: 'Add feedback about this specific answer...',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  onChanged: (value) => _onCommentChanged(questionIndex, value),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}