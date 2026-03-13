class MeditationModel 
{
  final String id;
  final String title;
  final String duration;
  final int durationMinutes;
  final String audioFile;
  final String icon;

  MeditationModel({
    required this.id,
    required this.title,
    required this.duration,
    required this.durationMinutes,
    required this.audioFile,
    required this.icon,
  });

  static List<MeditationModel> getSessions() 
  {

    return [
      MeditationModel(
        id: '1',
        title: '5 Minute Relaxation',
        duration: '5 min',
        durationMinutes: 5,
        audioFile: 'assets/audio/meditation1.wav',
        icon: 'spa',
      ),

      MeditationModel(
        id: '2',
        title: '10 Minute Stress Relief',
        duration: '10 min',
        durationMinutes: 10,
        audioFile: 'assets/audio/meditation2.wav',
        icon: 'self_improvement',
      ),

      MeditationModel(
        id: '3',
        title: '15 Minute Deep Meditation',
        duration: '15 min',
        durationMinutes: 15,
        audioFile: 'assets/audio/meditation1.wav',
        icon: 'psychology',
      ),

      MeditationModel(
        id: '4',
        title: 'Sleep Meditation',
        duration: '20 min',
        durationMinutes: 20,
        audioFile: 'assets/audio/meditation2.wav',
        icon: 'nightlight_round',
      ),
      
    ];
  }
}
