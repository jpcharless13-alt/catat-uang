// Part file for CatatScreen: voice input handling (mic controls, speech events)
// ignore_for_file: invalid_use_of_protected_member, library_private_types_in_public_api

part of 'package:catat_uang/screens/catat_screen.dart';

extension VoiceInputHandler on _CatatScreenState {
  void initSpeech() async {
    _speechEnabled = await _speechToText.initialize();
    if (mounted) setState(() {});
  }

  void onSpeechResult(SpeechRecognitionResult result) {
    if (mounted) {
      setState(() => _hasilRekaman = result.recognizedWords);
    }

    final spoken = result.recognizedWords;

    if (!result.finalResult) {
      if (spoken.trim().isNotEmpty) {
        final prev = _bestSpeechBuffer;
        final pick =
            VoiceProcessingService.selectBestSpeechCandidate(spoken, prev);
        if (pick != prev) {
          _bestSpeechBuffer = pick;
        }
      }
      return;
    }

    String candidate = VoiceProcessingService.selectBestSpeechCandidate(
        spoken, _bestSpeechBuffer);
    if (candidate.trim().isNotEmpty) {
      final toProcess = candidate;
      _bestSpeechBuffer = '';
      processVoiceCommand(toProcess);
    }
  }

  void startListening(String mode) {
    setState(() {
      _activeMode = mode;
      _isListening = true;
      _aiInsightWidget = null;
      _bestSpeechBuffer = '';
    });
    _speechToText.listen(
      onResult: onSpeechResult,
      localeId: 'id_ID',
      listenFor: const Duration(seconds: 45),
      pauseFor: const Duration(seconds: 10),
      listenOptions: SpeechListenOptions(
        partialResults: true,
        onDevice: false,
        listenMode: ListenMode.dictation,
      ),
    );
  }

  void stopListening() {
    if (_isListening && mounted) {
      _speechToText.stop();
      setState(() => _isListening = false);
    }
  }

  void toggleListening(String mode) async {
    if (!_speechEnabled) return;

    if (_isListening) {
      stopListening();
    } else {
      bool available = await _speechToText.initialize();
      if (!mounted) return;

      if (available) {
        startListening(mode);
      }
    }
  }
}
