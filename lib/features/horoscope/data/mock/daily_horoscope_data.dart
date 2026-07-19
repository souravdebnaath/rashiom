import '../models/daily_horoscope.dart';
import '../zodiac_signs.dart';

final Map<String, DailyHoroscope> dailyHoroscopeData = {
  'Aries': DailyHoroscope(
    sign: zodiacSigns[0],
    date: DateTime.now(),
    rating: 4.0,
    mood: 'Energetic & Confident',
    luckyNumber: 9,
    luckyColor: 'Red',
    luckyColorHex: '#EF4444',
    luckyTime: '2:00 PM – 3:30 PM',
    advice:
        'Take the lead on a project you have been avoiding. Your natural confidence will inspire others today.',
    dont:
        'Avoid impulsive decisions, especially regarding finances. Think twice before making big purchases.',
    affirmation:
        'I am bold, courageous, and ready to take on any challenge that comes my way.',
    prediction:
        'Today is a day of new beginnings for you, Aries. The stars are aligned in your favor, bringing opportunities for growth in both personal and professional spheres. Your energy levels are high, making it an excellent day to start new projects or take initiative on pending tasks. In relationships, open communication will strengthen your bonds. Financial prospects look positive, but caution is advised with impulsive spending. Trust your instincts — they rarely lead you astray.',
  ),
  'Taurus': DailyHoroscope(
    sign: zodiacSigns[1],
    date: DateTime.now(),
    rating: 4.5,
    mood: 'Grounded & Productive',
    luckyNumber: 6,
    luckyColor: 'Green',
    luckyColorHex: '#10B981',
    luckyTime: '10:00 AM – 11:30 AM',
    advice:
        'Focus on long-term goals today. Your persistence will pay off in ways you do not expect.',
    dont:
        'Do not resist change, especially at work. Flexibility will open new doors for you.',
    affirmation:
        'I am steady, reliable, and attract abundance through patience and hard work.',
    prediction:
        'Taurus, today brings a sense of stability and accomplishment. Your practical approach to challenges will earn you respect from colleagues and loved ones alike. The planetary alignment supports financial planning and investments. In matters of the heart, small gestures of affection will go a long way. Pay attention to your physical well-being — a short walk in nature will rejuvenate your spirit. Trust the process and enjoy the steady progress you are making.',
  ),
  'Gemini': DailyHoroscope(
    sign: zodiacSigns[2],
    date: DateTime.now(),
    rating: 3.5,
    mood: 'Curious & Sociable',
    luckyNumber: 5,
    luckyColor: 'Yellow',
    luckyColorHex: '#F59E0B',
    luckyTime: '11:00 AM – 12:30 PM',
    advice:
        'Reach out to an old friend today. A meaningful conversation could spark a wonderful idea.',
    dont:
        'Avoid scattering your energy across too many tasks. Focus on one thing at a time.',
    affirmation:
        'I embrace curiosity and let my intellect guide me toward meaningful connections.',
    prediction:
        'Gemini, your communication skills are at their peak today. This is an excellent time for negotiations, presentations, or important conversations. Social interactions will bring unexpected opportunities. However, with your mind racing in multiple directions, you may feel scattered. Prioritize your tasks and tackle them one by one. In love, being present and attentive will deepen your connection. A short trip or change of scenery could provide the inspiration you need.',
  ),
  'Cancer': DailyHoroscope(
    sign: zodiacSigns[3],
    date: DateTime.now(),
    rating: 4.0,
    mood: 'Nurturing & Reflective',
    luckyNumber: 2,
    luckyColor: 'Silver',
    luckyColorHex: '#C0C0C0',
    luckyTime: '5:00 PM – 6:30 PM',
    advice:
        'Spend quality time with family today. Your nurturing presence will heal old wounds.',
    dont:
        'Do not bottle up your emotions. Share what you are feeling with someone you trust.',
    affirmation:
        'I am safe, loved, and supported. My sensitivity is my greatest strength.',
    prediction:
        'Dear Cancer, today the Moon influences your emotional world deeply. You may find yourself reflecting on past memories and relationships. This introspection is healthy and will bring clarity. At work, your intuitive understanding of colleagues needs will make you a valuable team member. Home and family take center stage — a heartfelt conversation with a family member could resolve a long-standing issue. Take time for self-care; a warm bath or meditation will soothe your soul.',
  ),
  'Leo': DailyHoroscope(
    sign: zodiacSigns[4],
    date: DateTime.now(),
    rating: 4.5,
    mood: 'Radiant & Charismatic',
    luckyNumber: 1,
    luckyColor: 'Gold',
    luckyColorHex: '#F59E0B',
    luckyTime: '12:00 PM – 1:30 PM',
    advice:
        'Step into the spotlight today. Your natural charisma will attract wonderful opportunities.',
    dont:
        'Avoid being overly dramatic in disagreements. Listen as much as you speak.',
    affirmation:
        'I shine brightly and inspire others with my courage, warmth, and generosity.',
    prediction:
        'Leo, the Sun shines brightly on you today, amplifying your natural magnetism and confidence. This is a fantastic day for creative pursuits and self-expression. At work, your leadership qualities will be recognized and appreciated. In romance, your warmth and generosity will make your partner feel truly special. Financial prospects look bright — an unexpected gain may come your way. Remember to share your light with others; a kind word or gesture can transform someones entire day.',
  ),
  'Virgo': DailyHoroscope(
    sign: zodiacSigns[5],
    date: DateTime.now(),
    rating: 3.5,
    mood: 'Analytical & Productive',
    luckyNumber: 5,
    luckyColor: 'Navy Blue',
    luckyColorHex: '#1E3A5F',
    luckyTime: '9:00 AM – 10:30 AM',
    advice:
        'Organize your workspace today. A clear environment will bring a clear mind.',
    dont:
        'Do not be overly critical of yourself or others. Perfection is a journey, not a destination.',
    affirmation:
        'I am capable, organized, and my attention to detail leads me to success.',
    prediction:
        'Virgo, your analytical abilities are sharp today, making it an excellent time for detailed work and problem-solving. Health matters come into focus — pay attention to your diet and exercise routine. At work, your meticulous approach will prevent a potential mistake. In relationships, try to see the bigger picture rather than focusing on minor flaws. A practical approach to finances will serve you well. Remember to take breaks; your mind needs rest to function at its best.',
  ),
  'Libra': DailyHoroscope(
    sign: zodiacSigns[6],
    date: DateTime.now(),
    rating: 4.0,
    mood: 'Harmonious & Diplomatic',
    luckyNumber: 7,
    luckyColor: 'Pink',
    luckyColorHex: '#EC4899',
    luckyTime: '3:00 PM – 4:30 PM',
    advice:
        'Mediate a conflict between friends or colleagues. Your balanced perspective is needed.',
    dont:
        'Do not avoid making decisions to keep the peace. Your opinion matters too.',
    affirmation:
        'I create balance and beauty in my life. Harmony flows through me naturally.',
    prediction:
        'Libra, balance and harmony are your guiding themes today. The planetary alignment favors creative collaborations and partnerships. In your professional life, teamwork will lead to breakthrough results. Romance is highlighted — a surprise gesture from a loved one could brighten your day. Your aesthetic sensibilities are heightened, making this a wonderful time for artistic pursuits or redecorating. Trust your sense of fairness when making decisions; it will guide you well.',
  ),
  'Scorpio': DailyHoroscope(
    sign: zodiacSigns[7],
    date: DateTime.now(),
    rating: 4.5,
    mood: 'Intense & Transformative',
    luckyNumber: 8,
    luckyColor: 'Deep Red',
    luckyColorHex: '#991B1B',
    luckyTime: '8:00 PM – 9:30 PM',
    advice:
        'Dive deep into a passion project today. Your intensity will produce remarkable results.',
    dont:
        'Avoid power struggles, especially at work. Choose collaboration over competition.',
    affirmation:
        'I am powerful, resilient, and capable of profound transformation.',
    prediction:
        'Scorpio, today holds transformative energy for you. Deep insights may surface during meditation or quiet reflection. In your career, a hidden opportunity is about to reveal itself — stay alert. Your emotional intensity can be channeled into creative or physical pursuits. In love, vulnerability will strengthen your bond more than control ever could. Financial investments made today with proper research could yield long-term benefits. Trust your intuition; it is your superpower.',
  ),
  'Sagittarius': DailyHoroscope(
    sign: zodiacSigns[8],
    date: DateTime.now(),
    rating: 4.0,
    mood: 'Adventurous & Optimistic',
    luckyNumber: 3,
    luckyColor: 'Purple',
    luckyColorHex: '#7C3AED',
    luckyTime: '6:00 AM – 7:30 AM',
    advice:
        'Start planning your next adventure. Even small explorations can bring great joy.',
    dont:
        'Do not make promises you cannot keep. Your optimism is wonderful, but be realistic.',
    affirmation:
        'I embrace life with joy and curiosity. Every day is a new adventure.',
    prediction:
        'Sagittarius, your adventurous spirit is calling today. The stars encourage you to expand your horizons — whether through travel, learning, or new experiences. In your professional life, an opportunity related to education or international connections may arise. Your optimism is infectious and will attract positive people. In relationships, shared adventures will strengthen your bonds. Financially, it is a good day to explore new income streams. Stay open to the unexpected.',
  ),
  'Capricorn': DailyHoroscope(
    sign: zodiacSigns[9],
    date: DateTime.now(),
    rating: 4.0,
    mood: 'Ambitious & Determined',
    luckyNumber: 4,
    luckyColor: 'Brown',
    luckyColorHex: '#78350F',
    luckyTime: '7:00 AM – 8:30 AM',
    advice:
        'Set a challenging but achievable goal for the week ahead. Your discipline will carry you through.',
    dont:
        'Do not neglect your personal life for work. Balance is key to sustained success.',
    affirmation:
        'I am disciplined, focused, and my steady efforts lead to great achievements.',
    prediction:
        'Capricorn, your ambition and determination are at an all-time high today. The planetary alignment supports career advancement and long-term planning. A senior colleague or mentor may offer valuable guidance — listen carefully. In finances, disciplined saving and investing will set you up for future security. In love, showing your softer side will deepen intimacy. Your reputation is growing; continue to lead with integrity and hard work.',
  ),
  'Aquarius': DailyHoroscope(
    sign: zodiacSigns[10],
    date: DateTime.now(),
    rating: 3.5,
    mood: 'Innovative & Independent',
    luckyNumber: 11,
    luckyColor: 'Electric Blue',
    luckyColorHex: '#3B82F6',
    luckyTime: '4:00 PM – 5:30 PM',
    advice:
        'Brainstorm solutions to a community problem. Your unique perspective is valuable.',
    dont:
        'Do not isolate yourself. Even independent thinkers need connection and support.',
    affirmation:
        'I am original, visionary, and my ideas have the power to change the world.',
    prediction:
        'Aquarius, your innovative mind is buzzing with ideas today. This is an excellent time for brainstorming and creative problem-solving. Technology and social causes are highlighted — you may feel inspired to contribute to a community project. In relationships, give your loved ones the same freedom you value for yourself. Financially, an unconventional approach could lead to gains. Your humanitarian instincts are strong; following them will bring fulfillment.',
  ),
  'Pisces': DailyHoroscope(
    sign: zodiacSigns[11],
    date: DateTime.now(),
    rating: 4.0,
    mood: 'Dreamy & Compassionate',
    luckyNumber: 7,
    luckyColor: 'Sea Green',
    luckyColorHex: '#059669',
    luckyTime: '9:00 PM – 10:30 PM',
    advice:
        'Channel your creativity into art, music, or writing today. Your imagination is limitless.',
    dont:
        'Do not escape into fantasy when reality calls. Ground yourself with practical actions.',
    affirmation:
        'I am connected to the divine flow of the universe. My dreams guide me toward my purpose.',
    prediction:
        'Pisces, your intuition and creativity are extraordinarily strong today. Artistic pursuits will bring deep satisfaction and possibly recognition. In your emotional life, you may feel more sensitive than usual — honor these feelings without being overwhelmed by them. A spiritual practice like meditation or journaling will provide clarity. At work, your compassionate approach will resolve a team conflict. In love, romantic gestures and dreamy conversations are favored.',
  ),
};
