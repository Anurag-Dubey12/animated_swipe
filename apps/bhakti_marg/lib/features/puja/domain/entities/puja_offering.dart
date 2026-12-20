/// The steps of a simple panchopachara-style home puja, in traditional order.
enum PujaOffering {
  jal('Jal', 'जल', 'Offer water (achamana / abhishek)', '💧'),
  tilak('Tilak', 'तिलक', 'Apply kumkum & chandan', '🔴'),
  pushp('Pushp', 'पुष्प', 'Shower flowers', '🌸'),
  dhoop('Dhoop', 'धूप', 'Light incense', '🪔'),
  deep('Deep', 'दीप', 'Light the diya', '🔥'),
  naivedya('Naivedya', 'नैवेद्य', 'Offer prasad', '🍯'),
  ghanti('Ghanti', 'घंटी', 'Ring the temple bell', '🔔'),
  shankh('Shankh', 'शंख', 'Blow the conch', '🐚'),
  aarti('Aarti', 'आरती', 'Perform aarti', '🪔');

  const PujaOffering(this.label, this.labelHi, this.hint, this.emoji);
  final String label;
  final String labelHi;
  final String hint;
  final String emoji;
}
