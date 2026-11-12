class AthleteProfileModel {
  dynamic athleteId,
      applicationId,
      phone,
      city,
      instagramUsername,
      tiktokUsername,
      youtubeUsername,
      trainingFocus;

  AthleteProfileModel({
    this.athleteId,
    this.applicationId,
    this.phone,
    this.city,
    this.instagramUsername,
    this.tiktokUsername,
    this.youtubeUsername,
    this.trainingFocus,
  });

  AthleteProfileModel.fromJson(Map<String, dynamic> json) {
    athleteId = json["athlete_id"];
    applicationId = json["application_id"];
    phone = json["phone"];
    city = json["city"];
    instagramUsername = json["instagram_username"];
    tiktokUsername = json["tiktok_username"];
    youtubeUsername = json["youtube_username"];
    trainingFocus = json["training_focus"];
  }
}
