class BusStop {
  final String name;
  final String tamil;
  final double lat;
  final double lng;
  final String district;

  const BusStop(this.name, this.tamil, this.lat, this.lng,
      [this.district = '']);

  Map<String, dynamic> toMap() => {
        'name': name,
        'tamil': tamil,
        'lat': lat,
        'lng': lng,
        'district': district,
      };

  factory BusStop.fromMap(Map<String, dynamic> m) => BusStop(
        m['name'] as String,
        (m['tamil'] ?? '') as String,
        (m['lat'] as num).toDouble(),
        (m['lng'] as num).toDouble(),
        (m['district'] ?? '') as String,
      );
}

/// Sorted A-Z for the search list.
List<BusStop> get kBusStops =>
    ([..._districtHQs, ..._towns, ..._terminals]
      ..sort((a, b) => a.name.compareTo(b.name)));

// ---------------------------------------------------------------------------
// All 38 district headquarters of Tamil Nadu
// ---------------------------------------------------------------------------
const List<BusStop> _districtHQs = [
  BusStop('Ariyalur', 'அரியலூர்', 11.1401, 79.0786, 'Ariyalur'),
  BusStop('Chengalpattu', 'செங்கல்பட்டு', 12.6819, 79.9888, 'Chengalpattu'),
  BusStop('Chennai', 'சென்னை', 13.0827, 80.2707, 'Chennai'),
  BusStop('Coimbatore', 'கோயம்புத்தூர்', 11.0168, 76.9558, 'Coimbatore'),
  BusStop('Cuddalore', 'கடலூர்', 11.7480, 79.7714, 'Cuddalore'),
  BusStop('Dharmapuri', 'தருமபுரி', 12.1211, 78.1582, 'Dharmapuri'),
  BusStop('Dindigul', 'திண்டுக்கல்', 10.3673, 77.9803, 'Dindigul'),
  BusStop('Erode', 'ஈரோடு', 11.3410, 77.7172, 'Erode'),
  BusStop('Kallakurichi', 'கள்ளக்குறிச்சி', 11.7384, 78.9597, 'Kallakurichi'),
  BusStop('Kanchipuram', 'காஞ்சிபுரம்', 12.8342, 79.7036, 'Kanchipuram'),
  BusStop('Nagercoil', 'நாகர்கோவில்', 8.1833, 77.4119, 'Kanyakumari'),
  BusStop('Karur', 'கரூர்', 10.9601, 78.0766, 'Karur'),
  BusStop('Krishnagiri', 'கிருஷ்ணகிரி', 12.5186, 78.2137, 'Krishnagiri'),
  BusStop('Madurai', 'மதுரை', 9.9252, 78.1198, 'Madurai'),
  BusStop('Mayiladuthurai', 'மயிலாடுதுறை', 11.1018, 79.6522, 'Mayiladuthurai'),
  BusStop('Nagapattinam', 'நாகப்பட்டினம்', 10.7672, 79.8449, 'Nagapattinam'),
  BusStop('Namakkal', 'நாமக்கல்', 11.2189, 78.1674, 'Namakkal'),
  BusStop('Ooty (Udhagamandalam)', 'உதகமண்டலம்', 11.4102, 76.6950, 'Nilgiris'),
  BusStop('Perambalur', 'பெரம்பலூர்', 11.2342, 78.8808, 'Perambalur'),
  BusStop('Pudukkottai', 'புதுக்கோட்டை', 10.3797, 78.8208, 'Pudukkottai'),
  BusStop('Ramanathapuram', 'இராமநாதபுரம்', 9.3639, 78.8395, 'Ramanathapuram'),
  BusStop('Ranipet', 'இராணிப்பேட்டை', 12.9224, 79.3333, 'Ranipet'),
  BusStop('Salem', 'சேலம்', 11.6643, 78.1460, 'Salem'),
  BusStop('Sivaganga', 'சிவகங்கை', 9.8433, 78.4809, 'Sivaganga'),
  BusStop('Tenkasi', 'தென்காசி', 8.9594, 77.3152, 'Tenkasi'),
  BusStop('Thanjavur', 'தஞ்சாவூர்', 10.7870, 79.1378, 'Thanjavur'),
  BusStop('Theni', 'தேனி', 10.0104, 77.4768, 'Theni'),
  BusStop('Thoothukudi', 'தூத்துக்குடி', 8.7642, 78.1348, 'Thoothukudi'),
  BusStop('Tiruchirappalli', 'திருச்சிராப்பள்ளி', 10.7905, 78.7047, 'Tiruchirappalli'),
  BusStop('Tirunelveli', 'திருநெல்வேலி', 8.7139, 77.7567, 'Tirunelveli'),
  BusStop('Tirupathur', 'திருப்பத்தூர்', 12.4955, 78.5679, 'Tirupathur'),
  BusStop('Tiruppur', 'திருப்பூர்', 11.1085, 77.3411, 'Tiruppur'),
  BusStop('Tiruvallur', 'திருவள்ளூர்', 13.1431, 79.9086, 'Tiruvallur'),
  BusStop('Tiruvannamalai', 'திருவண்ணாமலை', 12.2253, 79.0747, 'Tiruvannamalai'),
  BusStop('Tiruvarur', 'திருவாரூர்', 10.7661, 79.6344, 'Tiruvarur'),
  BusStop('Vellore', 'வேலூர்', 12.9165, 79.1325, 'Vellore'),
  BusStop('Viluppuram', 'விழுப்புரம்', 11.9401, 79.4861, 'Viluppuram'),
  BusStop('Virudhunagar', 'விருதுநகர்', 9.5850, 77.9570, 'Virudhunagar'),
];

// ---------------------------------------------------------------------------
// Major towns on bus routes (grouped by district)
// ---------------------------------------------------------------------------
const List<BusStop> _towns = [
  // Coimbatore / Tiruppur / Nilgiris
  BusStop('Pollachi', 'பொள்ளாச்சி', 10.6609, 77.0048, 'Coimbatore'),
  BusStop('Mettupalayam', 'மேட்டுப்பாளையம்', 11.2991, 76.9370, 'Coimbatore'),
  BusStop('Valparai', 'வால்பாறை', 10.3270, 76.9550, 'Coimbatore'),
  BusStop('Udumalaipettai', 'உடுமலைப்பேட்டை', 10.5857, 77.2479, 'Tiruppur'),
  BusStop('Palladam', 'பல்லடம்', 10.9910, 77.2870, 'Tiruppur'),
  BusStop('Avinashi', 'அவிநாசி', 11.1927, 77.2688, 'Tiruppur'),
  BusStop('Dharapuram', 'தாராபுரம்', 10.7380, 77.5170, 'Tiruppur'),
  BusStop('Kangeyam', 'காங்கேயம்', 11.0070, 77.5610, 'Tiruppur'),
  BusStop('Coonoor', 'குன்னூர்', 11.3530, 76.7959, 'Nilgiris'),
  BusStop('Gudalur', 'கூடலூர்', 11.5020, 76.4927, 'Nilgiris'),
  BusStop('Kotagiri', 'கோத்தகிரி', 11.4220, 76.8590, 'Nilgiris'),

  // Erode / Salem / Namakkal / Dharmapuri / Krishnagiri
  BusStop('Gobichettipalayam', 'கோபிசெட்டிபாளையம்', 11.4540, 77.4400, 'Erode'),
  BusStop('Bhavani', 'பவானி', 11.4455, 77.6821, 'Erode'),
  BusStop('Sathyamangalam', 'சத்தியமங்கலம்', 11.5053, 77.2381, 'Erode'),
  BusStop('Perundurai', 'பெருந்துறை', 11.2750, 77.5850, 'Erode'),
  BusStop('Attur', 'ஆத்தூர்', 11.5950, 78.6010, 'Salem'),
  BusStop('Mettur', 'மேட்டூர்', 11.7860, 77.8010, 'Salem'),
  BusStop('Omalur', 'ஓமலூர்', 11.7360, 78.0450, 'Salem'),
  BusStop('Sankari', 'சங்ககிரி', 11.4750, 77.8650, 'Salem'),
  BusStop('Yercaud', 'ஏற்காடு', 11.7750, 78.2090, 'Salem'),
  BusStop('Rasipuram', 'இராசிபுரம்', 11.4600, 78.1800, 'Namakkal'),
  BusStop('Tiruchengode', 'திருச்செங்கோடு', 11.3830, 77.8940, 'Namakkal'),
  BusStop('Paramathi Velur', 'பரமத்தி வேலூர்', 11.1500, 78.0100, 'Namakkal'),
  BusStop('Harur', 'அரூர்', 12.0500, 78.4800, 'Dharmapuri'),
  BusStop('Palacode', 'பாலக்கோடு', 12.3000, 78.0700, 'Dharmapuri'),
  BusStop('Pennagaram', 'பென்னாகரம்', 12.1330, 77.8960, 'Dharmapuri'),
  BusStop('Hosur', 'ஓசூர்', 12.7409, 77.8253, 'Krishnagiri'),
  BusStop('Shoolagiri', 'சூளகிரி', 12.6600, 78.0200, 'Krishnagiri'),
  BusStop('Denkanikottai', 'தேன்கனிக்கோட்டை', 12.5300, 77.7900, 'Krishnagiri'),
  BusStop('Uthangarai', 'ஊத்தங்கரை', 12.2650, 78.5380, 'Krishnagiri'),
  BusStop('Bargur', 'பர்கூர்', 12.5400, 78.3600, 'Krishnagiri'),

  // Karur / Trichy / Perambalur / Ariyalur
  BusStop('Krishnarayapuram', 'கிருஷ்ணராயபுரம்', 10.9500, 78.2600, 'Karur'),
  BusStop('Kulithalai', 'குளித்தலை', 10.9370, 78.4170, 'Karur'),
  BusStop('Srirangam', 'ஸ்ரீரங்கம்', 10.8628, 78.6930, 'Tiruchirappalli'),
  BusStop('Musiri', 'முசிறி', 10.9500, 78.4400, 'Tiruchirappalli'),
  BusStop('Lalgudi', 'லால்குடி', 10.8700, 78.8200, 'Tiruchirappalli'),
  BusStop('Manapparai', 'மணப்பாறை', 10.6070, 78.4280, 'Tiruchirappalli'),
  BusStop('Thuraiyur', 'துறையூர்', 11.1470, 78.6070, 'Tiruchirappalli'),
  BusStop('Jayankondam', 'ஜெயங்கொண்டம்', 11.2100, 79.3600, 'Ariyalur'),

  // Thanjavur / Tiruvarur / Nagapattinam / Mayiladuthurai / Pudukkottai
  BusStop('Kumbakonam', 'கும்பகோணம்', 10.9617, 79.3881, 'Thanjavur'),
  BusStop('Pattukkottai', 'பட்டுக்கோட்டை', 10.4250, 79.3190, 'Thanjavur'),
  BusStop('Papanasam', 'பாபநாசம்', 10.9250, 79.2720, 'Thanjavur'),
  BusStop('Orathanadu', 'ஒரத்தநாடு', 10.6200, 79.2800, 'Thanjavur'),
  BusStop('Peravurani', 'பேராவூரணி', 10.2900, 79.2000, 'Thanjavur'),
  BusStop('Mannargudi', 'மன்னார்குடி', 10.6600, 79.4500, 'Tiruvarur'),
  BusStop('Thiruthuraipoondi', 'திருத்துறைப்பூண்டி', 10.5300, 79.6400, 'Tiruvarur'),
  BusStop('Nannilam', 'நன்னிலம்', 10.8700, 79.6000, 'Tiruvarur'),
  BusStop('Vedaranyam', 'வேதாரண்யம்', 10.3720, 79.8500, 'Nagapattinam'),
  BusStop('Velankanni', 'வேளாங்கண்ணி', 10.6830, 79.8450, 'Nagapattinam'),
  BusStop('Sirkazhi', 'சீர்காழி', 11.2400, 79.7400, 'Mayiladuthurai'),
  BusStop('Aranthangi', 'அறந்தாங்கி', 10.1700, 79.0000, 'Pudukkottai'),
  BusStop('Karambakudi', 'கறம்பக்குடி', 10.4800, 79.1300, 'Pudukkottai'),

  // Cuddalore / Viluppuram / Kallakurichi / Tiruvannamalai
  BusStop('Chidambaram', 'சிதம்பரம்', 11.3993, 79.6915, 'Cuddalore'),
  BusStop('Vridhachalam', 'விருத்தாசலம்', 11.5167, 79.3333, 'Cuddalore'),
  BusStop('Neyveli', 'நெய்வேலி', 11.5470, 79.4870, 'Cuddalore'),
  BusStop('Panruti', 'பண்ருட்டி', 11.7710, 79.5520, 'Cuddalore'),
  BusStop('Tindivanam', 'திண்டிவனம்', 12.2390, 79.6560, 'Viluppuram'),
  BusStop('Gingee', 'செஞ்சி', 12.2530, 79.4170, 'Viluppuram'),
  BusStop('Tirukoilur', 'திருக்கோவிலூர்', 11.9660, 79.2040, 'Kallakurichi'),
  BusStop('Ulundurpet', 'உளுந்தூர்பேட்டை', 11.6900, 79.2900, 'Kallakurichi'),
  BusStop('Sankarapuram', 'சங்கராபுரம்', 11.8900, 78.8800, 'Kallakurichi'),
  BusStop('Arani', 'ஆரணி', 12.6670, 79.2850, 'Tiruvannamalai'),
  BusStop('Cheyyar', 'செய்யாறு', 12.6600, 79.5430, 'Tiruvannamalai'),
  BusStop('Polur', 'போளூர்', 12.5130, 79.1270, 'Tiruvannamalai'),
  BusStop('Vandavasi', 'வந்தவாசி', 12.5060, 79.6150, 'Tiruvannamalai'),

  // Vellore / Ranipet / Tirupathur
  BusStop('Katpadi', 'காட்பாடி', 12.9700, 79.1500, 'Vellore'),
  BusStop('Gudiyatham', 'குடியாத்தம்', 12.9490, 78.8720, 'Vellore'),
  BusStop('Ambur', 'ஆம்பூர்', 12.7900, 78.7160, 'Tirupathur'),
  BusStop('Vaniyambadi', 'வாணியம்பாடி', 12.6830, 78.6200, 'Tirupathur'),
  BusStop('Jolarpet', 'ஜோலார்பேட்டை', 12.5670, 78.5730, 'Tirupathur'),
  BusStop('Arakkonam', 'அரக்கோணம்', 13.0840, 79.6700, 'Ranipet'),
  BusStop('Walajapet', 'வாலாஜாபேட்டை', 12.9230, 79.3680, 'Ranipet'),
  BusStop('Sholingur', 'சோளிங்கர்', 13.1170, 79.4200, 'Ranipet'),

  // Chennai region
  BusStop('Tambaram', 'தாம்பரம்', 12.9249, 80.1000, 'Chengalpattu'),
  BusStop('Mahabalipuram', 'மாமல்லபுரம்', 12.6269, 80.1927, 'Chengalpattu'),
  BusStop('Madurantakam', 'மதுராந்தகம்', 12.5000, 79.8900, 'Chengalpattu'),
  BusStop('Sriperumbudur', 'ஸ்ரீபெரும்புதூர்', 12.9650, 79.9420, 'Kanchipuram'),
  BusStop('Uthiramerur', 'உத்திரமேரூர்', 12.6100, 79.7600, 'Kanchipuram'),
  BusStop('Poonamallee', 'பூந்தமல்லி', 13.0470, 80.0970, 'Tiruvallur'),
  BusStop('Tiruttani', 'திருத்தணி', 13.1800, 79.6100, 'Tiruvallur'),
  BusStop('Gummidipoondi', 'கும்மிடிப்பூண்டி', 13.4080, 80.1100, 'Tiruvallur'),
  BusStop('Ponneri', 'பொன்னேரி', 13.3400, 80.1900, 'Tiruvallur'),

  // Madurai / Dindigul / Theni / Sivaganga / Ramanathapuram
  BusStop('Melur', 'மேலூர்', 10.0300, 78.3400, 'Madurai'),
  BusStop('Usilampatti', 'உசிலம்பட்டி', 9.9700, 77.7900, 'Madurai'),
  BusStop('Vadipatti', 'வாடிப்பட்டி', 10.0800, 77.9500, 'Madurai'),
  BusStop('Thirumangalam', 'திருமங்கலம்', 9.8230, 77.9880, 'Madurai'),
  BusStop('Palani', 'பழனி', 10.4500, 77.5167, 'Dindigul'),
  BusStop('Kodaikanal', 'கொடைக்கானல்', 10.2381, 77.4892, 'Dindigul'),
  BusStop('Oddanchatram', 'ஒட்டன்சத்திரம்', 10.4800, 77.7500, 'Dindigul'),
  BusStop('Vedasandur', 'வேடசந்தூர்', 10.5300, 77.9500, 'Dindigul'),
  BusStop('Batlagundu', 'பத்தலகுண்டு', 10.1650, 77.7500, 'Dindigul'),
  BusStop('Natham', 'நத்தம்', 10.2200, 78.2400, 'Dindigul'),
  BusStop('Periyakulam', 'பெரியகுளம்', 10.1200, 77.5400, 'Theni'),
  BusStop('Cumbum', 'கம்பம்', 9.7350, 77.2850, 'Theni'),
  BusStop('Bodinayakanur', 'போடிநாயக்கனூர்', 10.0120, 77.3490, 'Theni'),
  BusStop('Karaikudi', 'காரைக்குடி', 10.0735, 78.7800, 'Sivaganga'),
  BusStop('Devakottai', 'தேவகோட்டை', 9.9500, 78.8200, 'Sivaganga'),
  BusStop('Manamadurai', 'மானாமதுரை', 9.6800, 78.4700, 'Sivaganga'),
  BusStop('Rameswaram', 'இராமேஸ்வரம்', 9.2876, 79.3129, 'Ramanathapuram'),
  BusStop('Paramakudi', 'பரமக்குடி', 9.5460, 78.5900, 'Ramanathapuram'),
  BusStop('Mudukulathur', 'முதுகுளத்தூர்', 9.3400, 78.5100, 'Ramanathapuram'),
  BusStop('Thondi', 'தொண்டி', 9.7400, 79.0200, 'Ramanathapuram'),

  // Virudhunagar / Thoothukudi / Tirunelveli / Tenkasi / Kanyakumari
  BusStop('Sivakasi', 'சிவகாசி', 9.4533, 77.7979, 'Virudhunagar'),
  BusStop('Rajapalayam', 'இராஜபாளையம்', 9.4511, 77.5536, 'Virudhunagar'),
  BusStop('Srivilliputhur', 'ஸ்ரீவில்லிபுத்தூர்', 9.5120, 77.6330, 'Virudhunagar'),
  BusStop('Aruppukkottai', 'அருப்புக்கோட்டை', 9.5084, 78.0960, 'Virudhunagar'),
  BusStop('Kovilpatti', 'கோவில்பட்டி', 9.1717, 77.8690, 'Thoothukudi'),
  BusStop('Tiruchendur', 'திருச்செந்தூர்', 8.4970, 78.1203, 'Thoothukudi'),
  BusStop('Srivaikuntam', 'ஸ்ரீவைகுண்டம்', 8.6300, 77.9100, 'Thoothukudi'),
  BusStop('Sankarankovil', 'சங்கரன்கோவில்', 9.1710, 77.5370, 'Tenkasi'),
  BusStop('Courtallam', 'குற்றாலம்', 8.9330, 77.2760, 'Tenkasi'),
  BusStop('Sengottai', 'செங்கோட்டை', 8.9740, 77.2430, 'Tenkasi'),
  BusStop('Puliyangudi', 'புளியங்குடி', 9.1700, 77.4000, 'Tenkasi'),
  BusStop('Kadayanallur', 'கடையநல்லூர்', 9.0700, 77.3400, 'Tenkasi'),
  BusStop('Ambasamudram', 'அம்பாசமுத்திரம்', 8.7090, 77.4510, 'Tirunelveli'),
  BusStop('Nanguneri', 'நாங்குநேரி', 8.4900, 77.6600, 'Tirunelveli'),
  BusStop('Valliyur', 'வள்ளியூர்', 8.3860, 77.6170, 'Tirunelveli'),
  BusStop('Kanyakumari', 'கன்னியாகுமரி', 8.0883, 77.5385, 'Kanyakumari'),
  BusStop('Marthandam', 'மார்த்தாண்டம்', 8.3070, 77.2210, 'Kanyakumari'),
  BusStop('Thuckalay', 'தக்கலை', 8.2500, 77.3010, 'Kanyakumari'),
  BusStop('Colachel', 'குளச்சல்', 8.1790, 77.2530, 'Kanyakumari'),
];

// ---------------------------------------------------------------------------
// Major bus terminals inside big cities
// ---------------------------------------------------------------------------
const List<BusStop> _terminals = [
  BusStop('Chennai - Koyambedu (CMBT)', 'சென்னை - கோயம்பேடு', 13.0694, 80.1948, 'Chennai'),
  BusStop('Chennai - Kilambakkam (KCBT)', 'சென்னை - கிளாம்பாக்கம்', 12.8700, 80.0830, 'Chengalpattu'),
  BusStop('Madurai - Mattuthavani', 'மதுரை - மாட்டுத்தாவணி', 9.9455, 78.1620, 'Madurai'),
  BusStop('Madurai - Periyar', 'மதுரை - பெரியார்', 9.9170, 78.1130, 'Madurai'),
  BusStop('Coimbatore - Gandhipuram', 'கோவை - காந்திபுரம்', 11.0183, 76.9725, 'Coimbatore'),
  BusStop('Coimbatore - Ukkadam', 'கோவை - உக்கடம்', 10.9900, 76.9600, 'Coimbatore'),
  BusStop('Trichy - Chatram', 'திருச்சி - சத்திரம்', 10.8156, 78.6946, 'Tiruchirappalli'),
  BusStop('Salem - New Bus Stand', 'சேலம் - புதிய பேருந்து நிலையம்', 11.6743, 78.1280, 'Salem'),
];
