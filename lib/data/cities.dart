/// Built-in city database.
///
/// [tier] decides the base hotel price:
///   1 = metro (Delhi, Mumbai, Bengaluru...)
///   2 = big/ tourist city (Jaipur, Goa, Varanasi...)
///   3 = small town
///
/// [spots] are used to build the day-wise itinerary.
class CityInfo {
  final String name;
  final double lat;
  final double lon;
  final int tier;
  final List<String> spots;

  const CityInfo(this.name, this.lat, this.lon, this.tier, this.spots);
}

/// Key = lowercase city name (extra keys are aliases).
const Map<String, CityInfo> kCities = {
  // ---------- Metros ----------
  'delhi': CityInfo('Delhi', 28.6139, 77.2090, 1, [
    'India Gate',
    'Red Fort',
    'Qutub Minar',
    'Chandni Chowk',
    'Lotus Temple',
    'Humayun ka Maqbara',
  ]),
  'new delhi': CityInfo('New Delhi', 28.6139, 77.2090, 1, [
    'India Gate',
    'Red Fort',
    'Qutub Minar',
    'Chandni Chowk',
    'Lotus Temple',
    'Humayun ka Maqbara',
  ]),
  'mumbai': CityInfo('Mumbai', 19.0760, 72.8777, 1, [
    'Gateway of India',
    'Marine Drive',
    'Juhu Beach',
    'Elephanta Caves',
    'Colaba Causeway',
    'Bandra',
  ]),
  'bombay': CityInfo('Mumbai', 19.0760, 72.8777, 1, [
    'Gateway of India',
    'Marine Drive',
    'Juhu Beach',
    'Elephanta Caves',
    'Colaba Causeway',
    'Bandra',
  ]),
  'bengaluru': CityInfo('Bengaluru', 12.9716, 77.5946, 1, [
    'Lalbagh',
    'Cubbon Park',
    'Bangalore Palace',
    'MG Road',
    'ISKCON Temple',
    'Wonderla',
  ]),
  'bangalore': CityInfo('Bengaluru', 12.9716, 77.5946, 1, [
    'Lalbagh',
    'Cubbon Park',
    'Bangalore Palace',
    'MG Road',
    'ISKCON Temple',
    'Wonderla',
  ]),
  'hyderabad': CityInfo('Hyderabad', 17.3850, 78.4867, 1, [
    'Charminar',
    'Golconda Fort',
    'Hussain Sagar',
    'Ramoji Film City',
    'Salar Jung Museum',
  ]),
  'kolkata': CityInfo('Kolkata', 22.5726, 88.3639, 1, [
    'Victoria Memorial',
    'Howrah Bridge',
    'Dakshineswar',
    'Park Street',
    'Indian Museum',
  ]),
  'chennai': CityInfo('Chennai', 13.0827, 80.2707, 1, [
    'Marina Beach',
    'Kapaleeshwarar Temple',
    'Fort St. George',
    'Elliot Beach',
    'Mahabalipuram',
  ]),
  'pune': CityInfo('Pune', 18.5204, 73.8567, 1, [
    'Shaniwar Wada',
    'Aga Khan Palace',
    'Dagdusheth Temple',
    'Sinhagad Fort',
    'Koregaon Park',
  ]),
  'ahmedabad': CityInfo('Ahmedabad', 23.0225, 72.5714, 1, [
    'Sabarmati Ashram',
    'Adalaj Stepwell',
    'Kankaria Lake',
    'Manek Chowk',
    'Auto World Museum',
  ]),
  'lucknow': CityInfo('Lucknow', 26.8467, 80.9462, 2, [
    'Bara Imambara',
    'Rumi Darwaza',
    'Hazratganj',
    'Chota Imambara',
    'Gomti Riverfront',
  ]),

  // ---------- Tourist favourites ----------
  'jaipur': CityInfo('Jaipur', 26.9124, 75.7873, 2, [
    'Amber Fort',
    'Hawa Mahal',
    'City Palace',
    'Jantar Mantar',
    'Nahargarh Fort',
    'Jal Mahal',
  ]),
  'udaipur': CityInfo('Udaipur', 24.5854, 73.7125, 2, [
    'City Palace',
    'Lake Pichola',
    'Jag Mandir',
    'Saheliyon ki Bari',
    'Sajjangarh Palace',
  ]),
  'jodhpur': CityInfo('Jodhpur', 26.2389, 73.0243, 2, [
    'Mehrangarh Fort',
    'Jaswant Thada',
    'Clock Tower Bazaar',
    'Umaid Bhawan Palace',
  ]),
  'jaisalmer': CityInfo('Jaisalmer', 26.9157, 70.9083, 3, [
    'Jaisalmer Fort',
    'Sam Sand Dunes',
    'Patwon ki Haveli',
    'Gadisar Lake',
  ]),
  'agra': CityInfo('Agra', 27.1767, 78.0081, 2, [
    'Taj Mahal',
    'Agra Fort',
    'Mehtab Bagh',
    'Fatehpur Sikri',
    'Baby Taj',
  ]),
  'varanasi': CityInfo('Varanasi', 25.3176, 82.9739, 2, [
    'Kashi Vishwanath',
    'Ganga Aarti (Dashashwamedh)',
    'Sarnath',
    'Assi Ghat',
    'Boat ride at sunrise',
  ]),
  'varanasi (banaras)': CityInfo('Varanasi', 25.3176, 82.9739, 2, [
    'Kashi Vishwanath',
    'Ganga Aarti',
    'Sarnath',
    'Assi Ghat',
    'Boat ride at sunrise',
  ]),
  'goa': CityInfo('Goa', 15.2993, 74.1240, 2, [
    'Baga Beach',
    'Fort Aguada',
    'Dudhsagar Falls',
    'Old Goa Churches',
    'Anjuna Flea Market',
    'Palolem Beach',
  ]),
  'panaji': CityInfo('Panaji (Goa)', 15.4909, 73.8278, 2, [
    'Miramar Beach',
    'Fontainhas',
    'Fort Aguada',
    'Baga Beach',
    'Old Goa Churches',
  ]),
  'manali': CityInfo('Manali', 32.2396, 77.1887, 2, [
    'Solang Valley',
    'Hadimba Temple',
    'Old Manali',
    'Atal Tunnel',
    'Jogini Falls',
  ]),
  'shimla': CityInfo('Shimla', 31.1048, 77.1734, 2, [
    'Mall Road',
    'The Ridge',
    'Jakhoo Temple',
    'Kufri',
    'Christ Church',
  ]),
  'dharamshala': CityInfo('Dharamshala', 32.2190, 76.3234, 2, [
    'McLeod Ganj',
    'Bhagsu Falls',
    'Dal Lake',
    'Triund Trek',
    'Namgyal Monastery',
  ]),
  'rishikesh': CityInfo('Rishikesh', 30.0869, 78.2676, 2, [
    'Laxman Jhula',
    'Triveni Ghat',
    'River Rafting',
    'Beatles Ashram',
    'Neelkanth Mahadev',
  ]),
  'haridwar': CityInfo('Haridwar', 29.9457, 78.1642, 2, [
    'Har Ki Pauri',
    'Ganga Aarti',
    'Mansa Devi Temple',
    'Chandi Devi',
    'Shantikunj',
  ]),
  'amritsar': CityInfo('Amritsar', 31.6340, 74.8723, 2, [
    'Golden Temple',
    'Jallianwala Bagh',
    'Wagah Border',
    'Partition Museum',
    'Kesar Da Dhaba',
  ]),
  'chandigarh': CityInfo('Chandigarh', 30.7333, 76.7794, 1, [
    'Rock Garden',
    'Sukhna Lake',
    'Rose Garden',
    'Elante Mall',
  ]),
  'kochi': CityInfo('Kochi', 9.9312, 76.2673, 2, [
    'Fort Kochi',
    'Chinese Fishing Nets',
    'Mattancherry Palace',
    'Marine Drive',
    'Munnar day trip',
  ]),
  'cochin': CityInfo('Kochi', 9.9312, 76.2673, 2, [
    'Fort Kochi',
    'Chinese Fishing Nets',
    'Mattancherry Palace',
    'Marine Drive',
    'Munnar day trip',
  ]),
  'munnar': CityInfo('Munnar', 10.0889, 77.0595, 2, [
    'Tea Gardens',
    'Eravikulam National Park',
    'Mattupetty Dam',
    'Top Station',
    'Echo Point',
  ]),
  'alappuzha': CityInfo('Alappuzha', 9.4981, 76.3388, 2, [
    'Backwater Houseboat',
    'Alappuzha Beach',
    'Marari Beach',
    'Kuttanad',
  ]),
  'alleppey': CityInfo('Alappuzha', 9.4981, 76.3388, 2, [
    'Backwater Houseboat',
    'Alappuzha Beach',
    'Marari Beach',
    'Kuttanad',
  ]),
  'ooty': CityInfo('Ooty', 11.4102, 76.6950, 2, [
    'Botanical Garden',
    'Ooty Lake',
    'Doddabetta Peak',
    'Tea Museum',
    'Coonoor',
  ]),
  'coorg': CityInfo('Coorg', 12.4244, 75.7382, 2, [
    'Abbey Falls',
    'Raja Seat',
    'Dubare Elephant Camp',
    'Talakaveri',
    'Coffee Estate walk',
  ]),
  'mysuru': CityInfo('Mysuru', 12.2958, 76.6394, 2, [
    'Mysore Palace',
    'Chamundi Hills',
    'Brindavan Gardens',
    'Zoo',
    'St. Philomena Church',
  ]),
  'mysore': CityInfo('Mysuru', 12.2958, 76.6394, 2, [
    'Mysore Palace',
    'Chamundi Hills',
    'Brindavan Gardens',
    'Zoo',
    'St. Philomena Church',
  ]),
  'hampi': CityInfo('Hampi', 15.3350, 76.4600, 3, [
    'Virupaksha Temple',
    'Vittala Temple',
    'Matanga Hill sunset',
    'Elephant Stables',
  ]),
  'gokarna': CityInfo('Gokarna', 14.5479, 74.3188, 3, [
    'Om Beach',
    'Kudle Beach',
    'Mahabaleshwar Temple',
    'Paradise Beach',
  ]),
  'pondicherry': CityInfo('Pondicherry', 11.9416, 79.8083, 2, [
    'Promenade Beach',
    'Auroville',
    'White Town',
    'Paradise Beach',
    'Sri Aurobindo Ashram',
  ]),
  'puducherry': CityInfo('Pondicherry', 11.9416, 79.8083, 2, [
    'Promenade Beach',
    'Auroville',
    'White Town',
    'Paradise Beach',
    'Sri Aurobindo Ashram',
  ]),
  'darjeeling': CityInfo('Darjeeling', 27.0360, 88.2627, 2, [
    'Tiger Hill sunrise',
    'Batasia Loop',
    'Toy Train',
    'Happy Valley Tea Estate',
    'Peace Pagoda',
  ]),
  'gangtok': CityInfo('Gangtok', 27.3389, 88.6065, 2, [
    'MG Marg',
    'Rumtek Monastery',
    'Tsomgo Lake',
    'Nathula Pass',
    'Hanuman Tok',
  ]),
  'shillong': CityInfo('Shillong', 25.5788, 91.8933, 2, [
    'Umiam Lake',
    'Elephant Falls',
    'Police Bazaar',
    'Laitlum Canyons',
    'Mawlynnong',
  ]),
  'guwahati': CityInfo('Guwahati', 26.1445, 91.7362, 1, [
    'Kamakhya Temple',
    'Umananda Island',
    'Brahmaputra Cruise',
    'Fancy Bazaar',
  ]),
  'bhubaneswar': CityInfo('Bhubaneswar', 20.2961, 85.8245, 1, [
    'Lingaraj Temple',
    'Udayagiri Caves',
    'Dhauli',
    'Nandankanan Zoo',
  ]),
  'puri': CityInfo('Puri', 19.8135, 85.8312, 2, [
    'Jagannath Temple',
    'Puri Beach',
    'Konark Sun Temple',
    'Chilika Lake',
  ]),
  'patna': CityInfo('Patna', 25.5941, 85.1376, 2, [
    'Golghar',
    'Patna Museum',
    'Nalanda',
    'Bodh Gaya',
  ]),
  'bhopal': CityInfo('Bhopal', 23.2599, 77.4126, 2, [
    'Upper Lake',
    'Bhimbetka',
    'Sanchi Stupa',
    'Van Vihar',
  ]),
  'indore': CityInfo('Indore', 22.7196, 75.8577, 1, [
    'Rajwada Palace',
    'Sarafa Bazaar',
    'Lal Bagh Palace',
    'Patalpani Falls',
  ]),
  'nagpur': CityInfo('Nagpur', 21.1458, 79.0882, 1, [
    'Deekshabhoomi',
    'Futala Lake',
    'Sitabuldi Market',
    'Pench Tiger Reserve',
  ]),
  'surat': CityInfo('Surat', 21.1702, 72.8311, 1, [
    'Dumas Beach',
    'Surat Castle',
    'Sarthana Nature Park',
    'Dutch Garden',
  ]),
  'vadodara': CityInfo('Vadodara', 22.3072, 73.1812, 2, [
    'Laxmi Vilas Palace',
    'Sayaji Garden',
    'Champaner',
    'EME Temple',
  ]),
  'rajkot': CityInfo('Rajkot', 22.3039, 70.8022, 2, [
    'Watson Museum',
    'Race Course',
    'Khambhalida Caves',
  ]),
  'raipur': CityInfo('Raipur', 21.2514, 81.6296, 2, [
    'Marine Drive (Telibandha)',
    'Mahant Ghasidas Museum',
    'Nandan Van',
    'Chitrakote Falls',
  ]),
  'ranchi': CityInfo('Ranchi', 23.3441, 85.3096, 2, [
    'Hundru Falls',
    'Dassam Falls',
    'Rock Garden',
    'Bhagwan Birsa Museum',
  ]),
  'jabalpur': CityInfo('Jabalpur', 23.1815, 79.9864, 2, [
    'Bhedaghat',
    'Dhuandhar Falls',
    'Madan Mahal Fort',
  ]),
  'gwalior': CityInfo('Gwalior', 26.2183, 78.1828, 2, [
    'Gwalior Fort',
    'Jai Vilas Palace',
    'Tansen Tomb',
    'Sun Temple',
  ]),
  'nashik': CityInfo('Nashik', 19.9975, 73.7898, 2, [
    'Panchvati',
    'Sula Vineyards',
    'Trimbakeshwar',
    'Pandavleni Caves',
  ]),
  'aurangabad': CityInfo('Aurangabad', 19.8762, 75.3433, 2, [
    'Ajanta Caves',
    'Ellora Caves',
    'Bibi ka Maqbara',
    'Daulatabad Fort',
  ]),
  'kolhapur': CityInfo('Kolhapur', 16.7050, 74.2433, 2, [
    'Mahalaxmi Temple',
    'Rankala Lake',
    'Panhala Fort',
    'New Palace',
  ]),
  'madurai': CityInfo('Madurai', 9.9252, 78.1198, 2, [
    'Meenakshi Temple',
    'Thirumalai Nayakkar Mahal',
    'Gandhi Museum',
    'Vaigai Dam',
  ]),
  'thanjavur': CityInfo('Thanjavur', 10.7870, 79.1378, 3, [
    'Brihadeeswarar Temple',
    'Thanjavur Palace',
    'Saraswathi Mahal Library',
  ]),
  'coimbatore': CityInfo('Coimbatore', 11.0168, 76.9558, 2, [
    'Marudhamalai Temple',
    'VOC Park',
    'Isha Yoga Center',
    'Siruvani Falls',
  ]),
  'tirupati': CityInfo('Tirupati', 13.6288, 79.4192, 2, [
    'Tirumala Temple',
    'Sri Venkateswara Museum',
    'Chandragiri Fort',
    'Kapila Theertham',
  ]),
  'vijayawada': CityInfo('Vijayawada', 16.5062, 80.6480, 2, [
    'Kanaka Durga Temple',
    'Prakasam Barrage',
    'Bhavani Island',
    'Undavalli Caves',
  ]),
  'visakhapatnam': CityInfo('Visakhapatnam', 17.6868, 83.2185, 2, [
    'RK Beach',
    'Kailasagiri',
    'Submarine Museum',
    'Araku Valley',
  ]),
  'vizag': CityInfo('Visakhapatnam', 17.6868, 83.2185, 2, [
    'RK Beach',
    'Kailasagiri',
    'Submarine Museum',
    'Araku Valley',
  ]),
  'srinagar': CityInfo('Srinagar', 34.0837, 74.7973, 2, [
    'Dal Lake Shikara',
    'Mughal Gardens',
    'Shankaracharya Temple',
    'Gulmarg day trip',
  ]),
  'leh': CityInfo('Leh', 34.1526, 77.5771, 3, [
    'Pangong Lake',
    'Nubra Valley',
    'Leh Palace',
    'Magnetic Hill',
  ]),
  'jammu': CityInfo('Jammu', 32.7266, 74.8570, 2, [
    'Vaishno Devi',
    'Raghunath Temple',
    'Bahu Fort',
    'Patnitop',
  ]),
  'dehradun': CityInfo('Dehradun', 30.3165, 78.0322, 2, [
    'Robber\u2019s Cave',
    'Sahastradhara',
    'Mindrolling Monastery',
    'Mussoorie day trip',
  ]),
  'mussoorie': CityInfo('Mussoorie', 30.4598, 78.0644, 2, [
    'Kempty Falls',
    'Mall Road',
    'Gun Hill',
    'Company Garden',
  ]),
  'nainital': CityInfo('Nainital', 29.3919, 79.4542, 2, [
    'Naini Lake',
    'Snow View Point',
    'Naina Devi Temple',
    'Bhimtal',
  ]),
  'ludhiana': CityInfo('Ludhiana', 30.9010, 75.8573, 2, [
    'Punjab Agricultural University',
    'Rakh Bagh',
    'Nehru Rose Garden',
  ]),
  'jalandhar': CityInfo('Jalandhar', 31.3260, 75.5762, 2, [
    'Devi Talab Mandir',
    'Pushpa Gujral Science City',
    'Wonderland',
  ]),
  'gaya': CityInfo('Gaya', 24.7914, 85.0002, 3, [
    'Bodh Gaya',
    'Mahabodhi Temple',
    'Vishnupad Temple',
    'Dungeshwari Cave',
  ]),
  'bodh gaya': CityInfo('Bodh Gaya', 24.6961, 84.9868, 3, [
    'Mahabodhi Temple',
    'Great Buddha Statue',
    'Thai Monastery',
    'Nalanda day trip',
  ]),
  'ayodhya': CityInfo('Ayodhya', 26.7922, 82.1998, 3, [
    'Ram Mandir',
    'Hanuman Garhi',
    'Sarayu Ghat',
    'Kanak Bhawan',
  ]),
  'mathura': CityInfo('Mathura', 27.4924, 77.6737, 3, [
    'Krishna Janmabhoomi',
    'Dwarkadhish Temple',
    'Vrindavan',
    'Barsana',
  ]),
  'vrindavan': CityInfo('Vrindavan', 27.5806, 77.7006, 3, [
    'Banke Bihari Temple',
    'Prem Mandir',
    'ISKCON Vrindavan',
    'Nidhivan',
  ]),
  'pushkar': CityInfo('Pushkar', 26.4897, 74.5511, 3, [
    'Pushkar Lake',
    'Brahma Temple',
    'Savitri Temple',
    'Camel Safari',
  ]),
  'mount abu': CityInfo('Mount Abu', 24.5926, 72.7156, 3, [
    'Nakki Lake',
    'Dilwara Temples',
    'Guru Shikhar',
    'Sunset Point',
  ]),
  'kodaikanal': CityInfo('Kodaikanal', 10.2381, 77.4892, 2, [
    'Kodai Lake',
    'Coaker\u2019s Walk',
    'Bryant Park',
    'Pillar Rocks',
  ]),
  'wayanad': CityInfo('Wayanad', 11.6854, 76.1320, 2, [
    'Edakkal Caves',
    'Banasura Sagar Dam',
    'Kuruva Island',
    'Chembra Peak',
  ]),
  'khajjiar': CityInfo('Khajjiar', 32.5490, 76.0655, 3, [
    'Khajjiar Lake',
    'Kalatop Sanctuary',
    'Dauladhar Ranges',
  ]),
  'diu': CityInfo('Diu', 20.7144, 70.9874, 3, [
    'Diu Fort',
    'Nagoa Beach',
    'St. Paul\u2019s Church',
    'Ghoghla Beach',
  ]),
  'daman': CityInfo('Daman', 20.3974, 72.8328, 3, [
    'Devka Beach',
    'Moti Daman Fort',
    'Jampore Beach',
  ]),
  'siliguri': CityInfo('Siliguri', 26.7271, 88.3953, 2, [
    'Hong Kong Market',
    'Mahananda Sanctuary',
    'ISKCON Siliguri',
  ]),
  'imphal': CityInfo('Imphal', 24.8170, 93.9368, 2, [
    'Kangla Fort',
    'Loktak Lake',
    'Ima Keithel',
    'Shree Govindajee Temple',
  ]),
  'aizawl': CityInfo('Aizawl', 23.7271, 92.7176, 2, [
    'Durtlang Hills',
    'Mizoram State Museum',
    'Vantawng Falls',
  ]),
  'kohima': CityInfo('Kohima', 25.6751, 94.1086, 2, [
    'Kohima War Cemetery',
    'Hornbill Festival',
    'Dzukou Valley',
  ]),
  'itanagar': CityInfo('Itanagar', 27.0844, 93.6053, 2, [
    'Ita Fort',
    'Ganga Lake',
    'Tawang day trip',
  ]),
  'port blair': CityInfo('Port Blair', 11.6234, 92.7265, 2, [
    'Cellular Jail',
    'Radhanagar Beach',
    'Ross Island',
    'Elephant Beach',
  ]),
  'kanyakumari': CityInfo('Kanyakumari', 8.0883, 77.5385, 3, [
    'Vivekananda Rock',
    'Sunrise Point',
    'Thiruvalluvar Statue',
    'Padmanabhapuram Palace',
  ]),
  'rameswaram': CityInfo('Rameswaram', 9.2876, 79.3129, 3, [
    'Ramanathaswamy Temple',
    'Dhanushkodi',
    'Pamban Bridge',
    'APJ Abdul Kalam Memorial',
  ]),
  'madikeri': CityInfo('Madikeri', 12.4244, 75.7382, 2, [
    'Abbey Falls',
    'Raja Seat',
    'Omkareshwar Temple',
    'Talakaveri',
  ]),
  'khajuraho': CityInfo('Khajuraho', 24.8318, 79.9199, 3, [
    'Western Group Temples',
    'Kandariya Mahadev',
    'Light & Sound Show',
    'Panna National Park',
  ]),
  'orchha': CityInfo('Orchha', 25.3517, 78.6425, 3, [
    'Orchha Fort',
    'Ram Raja Temple',
    'Chaturbhuj Temple',
    'Betwa River',
  ]),
  'sanchi': CityInfo('Sanchi', 23.4793, 77.7398, 3, [
    'Sanchi Stupa',
    'Ashoka Pillar',
    'Archaeological Museum',
  ]),
  'somnath': CityInfo('Somnath', 20.8880, 70.4010, 3, [
    'Somnath Temple',
    'Bhalka Tirth',
    'Triveni Sangam',
    'Veraval Beach',
  ]),
  'dwarka': CityInfo('Dwarka', 22.2394, 68.9678, 3, [
    'Dwarkadhish Temple',
    'Bet Dwarka',
    'Nageshwar Jyotirlinga',
    'Sudama Setu',
  ]),
  'shirdi': CityInfo('Shirdi', 19.7645, 74.4760, 3, [
    'Sai Baba Samadhi Mandir',
    'Dwarkamai',
    'Shani Shingnapur',
  ]),
  'tirupati balaji': CityInfo('Tirupati', 13.6288, 79.4192, 2, [
    'Tirumala Temple',
    'Sri Venkateswara Museum',
    'Kapila Theertham',
  ]),
};

/// Look up a city by name (case insensitive, ignores extra spaces).
CityInfo? findCity(String raw) {
  final key = raw.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  if (key.isEmpty) return null;
  final direct = kCities[key];
  if (direct != null) return direct;
  // "jaipur rajasthan" -> "jaipur"
  for (final entry in kCities.entries) {
    if (key == entry.key || key.startsWith('${entry.key} ')) return entry.value;
  }
  // "new-delhi" -> "new delhi"
  final cleaned = key
      .replaceAll(RegExp(r'[-_,.]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return kCities[cleaned];
}

/// Suggestions for the autocomplete fields.
List<String> citySuggestions(String query) {
  final q = query.trim().toLowerCase();
  final names = <String>{};
  for (final c in kCities.values) {
    names.add(c.name);
  }
  final list = names.toList()..sort();
  if (q.isEmpty) return list.take(12).toList();
  return list.where((n) => n.toLowerCase().contains(q)).take(10).toList();
}
