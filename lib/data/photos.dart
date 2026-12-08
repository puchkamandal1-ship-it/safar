/// Famous jagahon ki asli photos (Wikimedia Commons se, credits
/// `assets/photos/CREDITS.txt` me). File na mile to purani canvas
/// art / pin icon dikhti hai — app kabhi tootega nahi.
const Map<String, String> kCityPhotos = {
  'udaipur': 'assets/photos/udaipur.jpg',
  'goa': 'assets/photos/goa.jpg',
  'manali': 'assets/photos/manali.jpg',
  'jaipur': 'assets/photos/jaipur.jpg',
  'leh': 'assets/photos/leh.jpg',
  'munnar': 'assets/photos/munnar.jpg',
  'varanasi': 'assets/photos/varanasi.jpg',
  'rishikesh': 'assets/photos/rishikesh.jpg',
  'port blair': 'assets/photos/port-blair.jpg',
  'darjeeling': 'assets/photos/darjeeling.jpg',
  'alappuzha': 'assets/photos/alappuzha.jpg',
  'jaisalmer': 'assets/photos/jaisalmer.jpg',
  'kochi': 'assets/photos/kochi.jpg',
  'shimla': 'assets/photos/shimla.jpg',
  'pondicherry': 'assets/photos/pondicherry.jpg',
  'hampi': 'assets/photos/hampi.jpg',
  'raipur': 'assets/photos/raipur.jpg',
};

/// Key format: `shehar|jagah` (sab chhote aksharon me) — taaki
/// ek hi naam ki jagah dusre shehar me galat photo na mile.
const Map<String, String> kSpotPhotos = {
  'udaipur|city palace': 'assets/photos/spot-city-palace-udaipur.jpg',
  'udaipur|lake pichola': 'assets/photos/spot-lake-pichola.jpg',
  'goa|baga beach': 'assets/photos/spot-baga-beach.jpg',
  'goa|dudhsagar falls': 'assets/photos/spot-dudhsagar-falls.jpg',
  'manali|solang valley': 'assets/photos/spot-solang-valley.jpg',
  'manali|hadimba temple': 'assets/photos/spot-hadimba-temple.jpg',
  'jaipur|amber fort': 'assets/photos/spot-amber-fort.jpg',
  'jaipur|hawa mahal': 'assets/photos/spot-hawa-mahal.jpg',
  'leh|pangong lake': 'assets/photos/spot-pangong-lake.jpg',
  'leh|nubra valley': 'assets/photos/spot-nubra-valley.jpg',
  'munnar|tea gardens': 'assets/photos/spot-tea-gardens.jpg',
  'munnar|eravikulam national park':
      'assets/photos/spot-eravikulam-national-park.jpg',
  'varanasi|kashi vishwanath': 'assets/photos/spot-kashi-vishwanath.jpg',
  'varanasi|ganga aarti (dashashwamedh)':
      'assets/photos/spot-ganga-aarti-dashashwamedh.jpg',
  'alappuzha|backwater houseboat': 'assets/photos/spot-backwater-houseboat.jpg',
  'alappuzha|alappuzha beach': 'assets/photos/spot-alappuzha-beach.jpg',
  'jaisalmer|jaisalmer fort': 'assets/photos/spot-jaisalmer-fort.jpg',
  'jaisalmer|sam sand dunes': 'assets/photos/spot-sam-sand-dunes.jpg',
  'kochi|chinese fishing nets': 'assets/photos/spot-chinese-fishing-nets.jpg',
  'kochi|fort kochi': 'assets/photos/spot-fort-kochi.jpg',
  'shimla|mall road': 'assets/photos/spot-mall-road.jpg',
  'shimla|the ridge': 'assets/photos/spot-the-ridge.jpg',
  'pondicherry|promenade beach': 'assets/photos/spot-promenade-beach.jpg',
  'pondicherry|auroville': 'assets/photos/spot-auroville.jpg',
  'hampi|virupaksha temple': 'assets/photos/spot-virupaksha-temple.jpg',
  'hampi|vittala temple': 'assets/photos/spot-vittala-temple.jpg',
  'raipur|chitrakote falls': 'assets/photos/spot-chitrakote-falls.jpg',
  'raipur|nandan van': 'assets/photos/spot-nandan-van.jpg',
  'rishikesh|laxman jhula': 'assets/photos/spot-laxman-jhula.jpg',
  'rishikesh|river rafting': 'assets/photos/spot-river-rafting.jpg',
  'port blair|cellular jail': 'assets/photos/spot-cellular-jail.jpg',
  'port blair|radhanagar beach': 'assets/photos/spot-radhanagar-beach.jpg',
  'darjeeling|tiger hill sunrise': 'assets/photos/spot-tiger-hill-sunrise.jpg',
  'darjeeling|toy train': 'assets/photos/spot-toy-train.jpg',
  'delhi|india gate': 'assets/photos/spot-india-gate.jpg',
  'delhi|red fort': 'assets/photos/spot-red-fort.jpg',
  'new delhi|india gate': 'assets/photos/spot-india-gate.jpg',
  'new delhi|red fort': 'assets/photos/spot-red-fort.jpg',
};

String? spotPhoto(String city, String spot) =>
    kSpotPhotos['${city.trim().toLowerCase()}|${spot.trim().toLowerCase()}'];
