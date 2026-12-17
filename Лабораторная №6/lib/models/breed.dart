class Breed {
  String? id;
  String? name;
  String? speciesId;
  String? lifeSpan;
  String? temperament;
  String? origin;
  String? countryCode;
  String? description;
  String? bredFor;
  String? perfectFor;
  String? breedGroup;
  String? history;
  String? altNames;
  String? wikipediaUrl;
  String? referenceImageId;

  Breed({this.id, this.name, this.speciesId, this.lifeSpan,
    this.temperament, this.origin, this.countryCode, this.description,
    this.bredFor, this.perfectFor, this.breedGroup, this.history,
    this.altNames, this.wikipediaUrl, this.referenceImageId});

  Breed.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    speciesId = json['species_id'];
    lifeSpan = json['life_span'];
    temperament = json['temperament'];
    origin = json['origin'];
    countryCode = json['country_code'];
    description = json['description'];
    bredFor = json['bred_for'];
    perfectFor = json['perfect_for'];
    breedGroup = json['breed_group'];
    history = json['history'];
    altNames = json['alt_names'];
    wikipediaUrl = json['wikipedia_url'];
    referenceImageId = json['reference_image_id'];
  }
}
