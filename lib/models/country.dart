class Country {
  final String code, iso, name, region, capital, currency, languages;
  Country.fromJson(Map<String, dynamic> data)
    : code = data['code'],
      iso = data['iso'],
      name = data['name'],
      region = data['region'],
      capital = data['capital'],
      currency = data['currency'],
      languages = data['languages'];
  bool matches(String query, String filter) =>
      (filter == 'All' || region == filter) &&
      '$name $capital'.toLowerCase().contains(query.trim().toLowerCase());
}

class Population {
  final String iso;
  final int count;
  Population.fromJson(Map<String, dynamic> json)
    : iso = json['countryiso3code'],
      count = json['value'];
}
