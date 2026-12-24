// What each Tasbeeh phrase means, keyed by its English meaning.
const Map<String, Map<String, String>> kDhikrMeanings = {
  'fa': {
    'Glory be to Allah':
        'پاک و منزه است خدا',
    'Praise be to Allah':
        'ستایش از آنِ خداست',
    'Allah is the Greatest':
        'خدا بزرگ‌تر است',
    'There is no god but Allah':
        'معبودی جز خدا نیست',
    'No power except with Allah':
        'هیچ نیرویی نیست جز به یاری خدا',
    'O Allah, send prayers and peace upon our Prophet Muhammad':
        'خدایا، بر پیامبرمان محمد درود و سلام فرست',
    'Glory be to Allah, and praise be to Him':
        'خدا را به پاکی می‌ستایم و سپاس از آنِ اوست',
    'Glory be to Allah, the Magnificent':
        'پاک است خدای بزرگ',
    'I seek forgiveness from Allah and repent to Him':
        'از خدا آمرزش می‌خواهم و به سوی او توبه می‌کنم',
    'There is no god but You; exalted are You. Indeed, I was among the wrongdoers.':
        'معبودی جز تو نیست؛ پاک و منزهی. همانا من از ستمکاران بودم.',
    'There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.':
        'معبودی جز خدای یگانه نیست و شریکی ندارد. فرمانروایی و ستایش از آنِ اوست و او بر هر چیزی تواناست.',
  },
  'ur': {
    'Glory be to Allah':
        'اللہ پاک ہے',
    'Praise be to Allah':
        'تمام تعریفیں اللہ کے لیے ہیں',
    'Allah is the Greatest':
        'اللہ سب سے بڑا ہے',
    'There is no god but Allah':
        'اللہ کے سوا کوئی معبود نہیں',
    'No power except with Allah':
        'اللہ کی مدد کے بغیر کوئی طاقت نہیں',
    'O Allah, send prayers and peace upon our Prophet Muhammad':
        'اے اللہ، ہمارے نبی محمد ﷺ پر درود و سلام بھیج',
    'Glory be to Allah, and praise be to Him':
        'اللہ پاک ہے اور اسی کی تعریف ہے',
    'Glory be to Allah, the Magnificent':
        'پاک ہے اللہ، عظمت والا',
    'I seek forgiveness from Allah and repent to Him':
        'میں اللہ سے مغفرت مانگتا ہوں اور اسی کی طرف توبہ کرتا ہوں',
    'There is no god but You; exalted are You. Indeed, I was among the wrongdoers.':
        'تیرے سوا کوئی معبود نہیں، تو پاک ہے۔ بے شک میں ہی ظالموں میں سے تھا۔',
    'There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.':
        'اللہ کے سوا کوئی معبود نہیں، وہ اکیلا ہے، اس کا کوئی شریک نہیں۔ اسی کی بادشاہی ہے اور اسی کی تعریف، اور وہ ہر چیز پر قادر ہے۔',
  },
  'id': {
    'Glory be to Allah':
        'Mahasuci Allah',
    'Praise be to Allah':
        'Segala puji bagi Allah',
    'Allah is the Greatest':
        'Allah Mahabesar',
    'There is no god but Allah':
        'Tiada tuhan selain Allah',
    'No power except with Allah':
        'Tiada daya kecuali dengan pertolongan Allah',
    'O Allah, send prayers and peace upon our Prophet Muhammad':
        'Ya Allah, limpahkanlah selawat dan salam kepada Nabi kami Muhammad',
    'Glory be to Allah, and praise be to Him':
        'Mahasuci Allah dan segala puji bagi-Nya',
    'Glory be to Allah, the Magnificent':
        'Mahasuci Allah Yang Mahaagung',
    'I seek forgiveness from Allah and repent to Him':
        'Aku memohon ampun kepada Allah dan bertobat kepada-Nya',
    'There is no god but You; exalted are You. Indeed, I was among the wrongdoers.':
        'Tiada tuhan selain Engkau, Mahasuci Engkau. Sungguh, aku termasuk orang-orang yang zalim.',
    'There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.':
        'Tiada tuhan selain Allah semata, tiada sekutu bagi-Nya. Milik-Nya kerajaan dan pujian, dan Dia Mahakuasa atas segala sesuatu.',
  },
  'fi': {
    'Glory be to Allah':
        'Ylistetty olkoon Allah',
    'Praise be to Allah':
        'Kiitos kuuluu Allahille',
    'Allah is the Greatest':
        'Allah on suurin',
    'There is no god but Allah':
        'Ei ole muuta jumalaa kuin Allah',
    'No power except with Allah':
        'Ei ole voimaa paitsi Allahin kautta',
    'O Allah, send prayers and peace upon our Prophet Muhammad':
        'Oi Allah, siunaa profeettaamme Muhammadia ja anna hänelle rauha',
    'Glory be to Allah, and praise be to Him':
        'Ylistetty olkoon Allah, ja Hänelle kuuluu kiitos',
    'Glory be to Allah, the Magnificent':
        'Ylistetty olkoon Allah, Mahtava',
    'I seek forgiveness from Allah and repent to Him':
        'Pyydän Allahilta anteeksiantoa ja käännyn katuen Hänen puoleensa',
    'There is no god but You; exalted are You. Indeed, I was among the wrongdoers.':
        'Ei ole muuta jumalaa kuin Sinä, ylistetty olet. Totisesti, olin väärintekijöiden joukossa.',
    'There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.':
        'Ei ole muuta jumalaa kuin yksin Allah, jolla ei ole vertaista. Hänen on valta ja Hänelle kuuluu kiitos, ja Hän kykenee kaikkeen.',
  },
  'sv': {
    'Glory be to Allah':
        'Ära vare Allah',
    'Praise be to Allah':
        'All lov tillkommer Allah',
    'Allah is the Greatest':
        'Allah är störst',
    'There is no god but Allah':
        'Det finns ingen gud utom Allah',
    'No power except with Allah':
        'Det finns ingen kraft utom genom Allah',
    'O Allah, send prayers and peace upon our Prophet Muhammad':
        'O Allah, välsigna vår profet Muhammed och skänk honom fred',
    'Glory be to Allah, and praise be to Him':
        'Ära vare Allah, och lov vare Honom',
    'Glory be to Allah, the Magnificent':
        'Ära vare Allah, den Väldige',
    'I seek forgiveness from Allah and repent to Him':
        'Jag ber Allah om förlåtelse och vänder mig ångerfullt till Honom',
    'There is no god but You; exalted are You. Indeed, I was among the wrongdoers.':
        'Det finns ingen gud utom Du; ärad vare Du. Sannerligen, jag var bland de orättfärdiga.',
    'There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.':
        'Det finns ingen gud utom Allah, den Ende, utan medgudar. Hans är väldet och Hans är lovet, och Han har makt över allting.',
  },
  'nb': {
    'Glory be to Allah':
        'Ære være Allah',
    'Praise be to Allah':
        'All lovprisning tilhører Allah',
    'Allah is the Greatest':
        'Allah er størst',
    'There is no god but Allah':
        'Det finnes ingen gud unntatt Allah',
    'No power except with Allah':
        'Det finnes ingen makt unntatt ved Allah',
    'O Allah, send prayers and peace upon our Prophet Muhammad':
        'Å Allah, velsign vår profet Muhammed og gi ham fred',
    'Glory be to Allah, and praise be to Him':
        'Ære være Allah, og lov være Ham',
    'Glory be to Allah, the Magnificent':
        'Ære være Allah, den Mektige',
    'I seek forgiveness from Allah and repent to Him':
        'Jeg ber Allah om tilgivelse og vender meg angrende til Ham',
    'There is no god but You; exalted are You. Indeed, I was among the wrongdoers.':
        'Det finnes ingen gud unntatt Deg; æret være Du. Sannelig, jeg var blant de urettferdige.',
    'There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.':
        'Det finnes ingen gud unntatt Allah alene, uten make. Hans er herredømmet og Hans er lovprisningen, og Han har makt over alle ting.',
  },
  'ja': {
    'Glory be to Allah':
        'アッラーに栄光あれ',
    'Praise be to Allah':
        'すべての称賛はアッラーにあり',
    'Allah is the Greatest':
        'アッラーは偉大なり',
    'There is no god but Allah':
        'アッラーのほかに神はなし',
    'No power except with Allah':
        'アッラーによらずして力はなし',
    'O Allah, send prayers and peace upon our Prophet Muhammad':
        'アッラーよ、私たちの預言者ムハンマドに祝福と平安を与えたまえ',
    'Glory be to Allah, and praise be to Him':
        'アッラーに栄光と称賛あれ',
    'Glory be to Allah, the Magnificent':
        '偉大なるアッラーに栄光あれ',
    'I seek forgiveness from Allah and repent to Him':
        'アッラーに赦しを請い、悔い改めます',
    'There is no god but You; exalted are You. Indeed, I was among the wrongdoers.':
        'あなたのほかに神はなし。あなたに栄光あれ。まことに私は不義を行う者の一人でした。',
    'There is no god but Allah alone, with no partner. His is the dominion and His is the praise, and He has power over all things.':
        'アッラーのほかに神はなし。唯一にして並ぶ者なし。大権と称賛はかれのもの。かれはすべてのことに全能なり。',
  },
};
