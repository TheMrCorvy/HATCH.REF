const defaultBootMessage = 'Welcome to your kaiju’s room.';

// Earlier releases saved even the built-in greetings in all caps.
String normalizeGreeting(String message) => switch (message.trim()) {
  'INITIALIZING VIRTUAL HABITAT... TITAN SPECIMEN OBSERVED.' =>
    defaultBootMessage,
  'WAKE UP, OPERATOR... CONTAINMENT LINK ESTABLISHED.' =>
    'Wake up, operator... Containment link established.',
  'OUTPOST_54 ONLINE. RADIATION LEVELS NOMINAL.' =>
    'Outpost 54 online. Radiation levels nominal.',
  final text => text,
};
